// Native macOS Apple Silicon webcam + Apple Vision Hand & Body Tracking backend for Bones.
// Compiled as Objective-C with -std=c17 -O2 (manual retain/release, no ARC required).

#import <AVFoundation/AVFoundation.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <Vision/Vision.h>
#include <dispatch/dispatch.h>
#include <math.h>
#include <os/lock.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

enum {
    CAM_TELEM_FLOATS = 40,
    CAM_UNAVAILABLE = -1,
    CAM_OFF = 0,
    CAM_STARTING = 1,
    CAM_LIVE = 2
};

typedef struct {
    float x;
    float y;
    float conf;
    int valid;
} CamPt;

typedef struct {
    int valid;
    int chirality; // -1 = left, 1 = right, 0 = unknown
    float conf;
    CamPt wrist;
    CamPt thumb_cmc, thumb_mp, thumb_ip, thumb_tip;
    CamPt index_mcp, index_pip, index_dip, index_tip;
    CamPt middle_mcp, middle_pip, middle_dip, middle_tip;
    CamPt ring_mcp, ring_pip, ring_dip, ring_tip;
    CamPt little_mcp, little_pip, little_dip, little_tip;
} HandData;

static os_unfair_lock g_lock = OS_UNFAIR_LOCK_INIT;
static int32_t g_status = CAM_OFF;
static int32_t g_want_on = 0;
static int32_t g_perm_requested = 0;
static float g_telem[CAM_TELEM_FLOATS];

// Owned exclusively by g_queue (never touched from render thread).
static dispatch_queue_t g_queue = NULL;
static dispatch_once_t g_queue_once;
static AVCaptureSession *g_session = nil;
static AVCaptureVideoDataOutput *g_output = nil;
static id<AVCaptureVideoDataOutputSampleBufferDelegate> g_delegate = nil;
static VNDetectHumanHandPoseRequest *g_hand_req API_AVAILABLE(macos(11.0)) = nil;
static VNDetectHumanBodyPoseRequest *g_body_req API_AVAILABLE(macos(11.0)) = nil;
static NSArray *g_requests = nil;
static uint32_t g_frame_seq = 0;

static int is_headless_env(void) {
    const char *hl = getenv("BONES_HEADLESS");
    return hl != NULL && hl[0] != '\0' && strcmp(hl, "0") != 0;
}

static void ensure_queue(void) {
    dispatch_once(&g_queue_once, ^{
        g_queue = dispatch_queue_create("com.createsomething.shivworks.vision", DISPATCH_QUEUE_SERIAL);
    });
}

static float clampf(float v, float lo, float hi) {
    return v < lo ? lo : (v > hi ? hi : v);
}

static float pt_dist(CamPt a, CamPt b, float aspect) {
    float dx = (b.x - a.x) * aspect;
    float dy = b.y - a.y;
    return hypotf(dx, dy);
}

static float vec_dot_norm(CamPt a, CamPt b, CamPt c, CamPt d, float aspect) {
    float ux = (b.x - a.x) * aspect;
    float uy = b.y - a.y;
    float vx = (d.x - c.x) * aspect;
    float vy = d.y - c.y;
    float lu = hypotf(ux, uy);
    float lv = hypotf(vx, vy);
    if (lu < 1e-5f || lv < 1e-5f) return 1.0f;
    return (ux * vx + uy * vy) / (lu * lv);
}

API_AVAILABLE(macos(11.0))
static CamPt read_body_pt(NSDictionary<VNHumanBodyPoseObservationJointName, VNRecognizedPoint *> *pts,
                          VNHumanBodyPoseObservationJointName key,
                          float min_conf) {
    CamPt p = {0.0f, 0.0f, 0.0f, 0};
    if (!pts) return p;
    VNRecognizedPoint *rp = [pts objectForKey:key];
    if (!rp || rp.confidence < min_conf) return p;
    p.x = 1.0f - (float)rp.location.x;
    p.y = (float)rp.location.y;
    p.conf = rp.confidence;
    p.valid = 1;
    return p;
}

API_AVAILABLE(macos(11.0))
static CamPt read_hand_pt(NSDictionary<VNHumanHandPoseObservationJointName, VNRecognizedPoint *> *pts,
                          VNHumanHandPoseObservationJointName key,
                          float min_conf) {
    CamPt p = {0.0f, 0.0f, 0.0f, 0};
    if (!pts) return p;
    VNRecognizedPoint *rp = [pts objectForKey:key];
    if (!rp || rp.confidence < min_conf) return p;
    p.x = 1.0f - (float)rp.location.x;
    p.y = (float)rp.location.y;
    p.conf = rp.confidence;
    p.valid = 1;
    return p;
}

static float compute_finger_curl(CamPt wrist, CamPt mcp, CamPt pip, CamPt dip, CamPt tip,
                                 float r_straight, float r_closed, float aspect) {
    if (!wrist.valid || !mcp.valid || !tip.valid) return 0.0f;
    float d_mcp = pt_dist(wrist, mcp, aspect);
    if (d_mcp < 1e-4f) return 0.0f;
    float d_tip = pt_dist(wrist, tip, aspect);
    float ratio = d_tip / d_mcp;
    float curl_dist = clampf((r_straight - ratio) / (r_straight - r_closed), 0.0f, 1.0f);

    if (pip.valid && dip.valid) {
        float dot_mcp = vec_dot_norm(wrist, mcp, mcp, pip, aspect);
        float dot_pip = vec_dot_norm(mcp, pip, pip, dip, aspect);
        float c_mcp = clampf((0.85f - dot_mcp) / 1.30f, 0.0f, 1.0f);
        float c_pip = clampf((0.92f - dot_pip) / 1.40f, 0.0f, 1.0f);
        float curl_ang = clampf(0.40f * c_mcp + 0.60f * c_pip, 0.0f, 1.0f);
        return clampf(0.65f * curl_dist + 0.35f * curl_ang, 0.0f, 1.0f);
    }
    return curl_dist;
}

static float compute_thumb_curl(const HandData *h, float depth_scale, float aspect) {
    if (!h->thumb_tip.valid || depth_scale < 1e-4f) return 0.0f;
    float curl_opp = 0.0f;
    int has_opp = 0;
    if (h->little_mcp.valid) {
        float d = pt_dist(h->thumb_tip, h->little_mcp, aspect) / depth_scale;
        curl_opp = clampf((1.35f - d) / (1.35f - 0.65f), 0.0f, 1.0f);
        has_opp = 1;
    } else if (h->index_mcp.valid) {
        float d = pt_dist(h->thumb_tip, h->index_mcp, aspect) / depth_scale;
        curl_opp = clampf((1.00f - d) / (1.00f - 0.40f), 0.0f, 1.0f);
        has_opp = 1;
    }

    int has_ang = h->thumb_cmc.valid && h->thumb_mp.valid && h->thumb_ip.valid;
    if (has_ang) {
        float d0 = vec_dot_norm(h->thumb_cmc, h->thumb_mp, h->thumb_mp, h->thumb_ip, aspect);
        float d1 = vec_dot_norm(h->thumb_mp, h->thumb_ip, h->thumb_ip, h->thumb_tip, aspect);
        float curl_ang = clampf((0.90f - 0.5f * (d0 + d1)) / 0.85f, 0.0f, 1.0f);
        return has_opp ? clampf(0.65f * curl_opp + 0.35f * curl_ang, 0.0f, 1.0f) : curl_ang;
    }
    return curl_opp;
}

static void write_hand_telemetry(float *dst, const HandData *h, int is_right, float aspect) {
    if (!h || !h->valid || !h->wrist.valid || !h->middle_mcp.valid) {
        memset(dst, 0, 15 * sizeof(float));
        return;
    }

    float depth_scale = pt_dist(h->wrist, h->middle_mcp, aspect);
    if (depth_scale < 1e-4f) {
        memset(dst, 0, 15 * sizeof(float));
        return;
    }

    // [0] conf
    dst[0] = clampf(h->conf, 0.0f, 1.0f);

    // [1..3] wrist (x, y, depth_scale)
    dst[1] = h->wrist.x;
    dst[2] = h->wrist.y;
    dst[3] = depth_scale;

    // [4..6] palm (dx, dy, roll_rad) in mirrored space
    float pdx = (h->middle_mcp.x - h->wrist.x) * aspect;
    float pdy = h->middle_mcp.y - h->wrist.y;
    float plen = hypotf(pdx, pdy);
    if (plen > 1e-5f) {
        dst[4] = pdx / plen;
        dst[5] = pdy / plen;
    } else {
        dst[4] = 0.0f;
        dst[5] = 1.0f;
    }

    if (h->index_mcp.valid && h->little_mcp.valid) {
        float rdx = (h->index_mcp.x - h->little_mcp.x) * aspect;
        float rdy = h->index_mcp.y - h->little_mcp.y;
        dst[6] = atan2f(rdy, rdx);
    } else {
        dst[6] = 0.0f;
    }

    // [7..11] curls [thumb, index, middle, ring, pinky]
    dst[7] = compute_thumb_curl(h, depth_scale, aspect);
    dst[8] = compute_finger_curl(h->wrist, h->index_mcp, h->index_pip, h->index_dip, h->index_tip, 1.95f, 0.90f, aspect);
    dst[9] = compute_finger_curl(h->wrist, h->middle_mcp, h->middle_pip, h->middle_dip, h->middle_tip, 1.98f, 0.90f, aspect);
    dst[10] = compute_finger_curl(h->wrist, h->ring_mcp, h->ring_pip, h->ring_dip, h->ring_tip, 1.92f, 0.88f, aspect);
    dst[11] = compute_finger_curl(h->wrist, h->little_mcp, h->little_pip, h->little_dip, h->little_tip, 1.75f, 0.85f, aspect);

    // [12] pinch (0..1)
    if (h->thumb_tip.valid && h->index_tip.valid) {
        float d_pinch = pt_dist(h->thumb_tip, h->index_tip, aspect) / depth_scale;
        dst[12] = clampf((0.85f - d_pinch) / (0.85f - 0.18f), 0.0f, 1.0f);
    } else {
        dst[12] = 0.0f;
    }

    // [13] spread (0..1)
    float gap_sum = 0.0f;
    int gap_cnt = 0;
    if (h->index_tip.valid && h->middle_tip.valid) {
        gap_sum += pt_dist(h->index_tip, h->middle_tip, aspect);
        gap_cnt++;
    }
    if (h->middle_tip.valid && h->ring_tip.valid) {
        gap_sum += pt_dist(h->middle_tip, h->ring_tip, aspect);
        gap_cnt++;
    }
    if (h->ring_tip.valid && h->little_tip.valid) {
        gap_sum += pt_dist(h->ring_tip, h->little_tip, aspect);
        gap_cnt++;
    }
    if (gap_cnt > 0) {
        float avg_gap = (gap_sum / (float)gap_cnt) / depth_scale;
        dst[13] = clampf((avg_gap - 0.24f) / (0.62f - 0.24f), 0.0f, 1.0f);
    } else {
        dst[13] = 0.0f;
    }

    // [14] palm_facing (0..1): cross((indexMCP - wrist), (pinkyMCP - wrist))
    // In mirrored view (+x right, +y up):
    //   LEFT hand palm facing camera  -> cross_z > 0
    //   RIGHT hand palm facing camera -> cross_z < 0
    if (h->index_mcp.valid && h->little_mcp.valid) {
        float ax = (h->index_mcp.x - h->wrist.x) * aspect;
        float ay = h->index_mcp.y - h->wrist.y;
        float bx = (h->little_mcp.x - h->wrist.x) * aspect;
        float by = h->little_mcp.y - h->wrist.y;
        float denom = hypotf(ax, ay) * hypotf(bx, by);
        if (denom > 1e-6f) {
            float sin_theta = (ax * by - ay * bx) / denom;
            float signed_palm = is_right ? -sin_theta : sin_theta;
            dst[14] = clampf(0.5f + signed_palm * 1.15f, 0.0f, 1.0f);
        } else {
            dst[14] = 0.5f;
        }
    } else {
        dst[14] = 0.5f;
    }
}

API_AVAILABLE(macos(11.0))
static void extract_hand(VNHumanHandPoseObservation *obs, HandData *out) {
    memset(out, 0, sizeof(*out));
    NSError *err = nil;
    NSDictionary<VNHumanHandPoseObservationJointName, VNRecognizedPoint *> *pts =
        [obs recognizedPointsForJointsGroupName:VNHumanHandPoseObservationJointsGroupNameAll error:&err];
    if (!pts || err) return;

    const float c_min = 0.15f;
    out->wrist = read_hand_pt(pts, VNHumanHandPoseObservationJointNameWrist, c_min);
    out->middle_mcp = read_hand_pt(pts, VNHumanHandPoseObservationJointNameMiddleMCP, c_min);
    if (!out->wrist.valid || !out->middle_mcp.valid) return;

    out->thumb_cmc = read_hand_pt(pts, VNHumanHandPoseObservationJointNameThumbCMC, c_min);
    out->thumb_mp = read_hand_pt(pts, VNHumanHandPoseObservationJointNameThumbMP, c_min);
    out->thumb_ip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameThumbIP, c_min);
    out->thumb_tip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameThumbTip, c_min);

    out->index_mcp = read_hand_pt(pts, VNHumanHandPoseObservationJointNameIndexMCP, c_min);
    out->index_pip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameIndexPIP, c_min);
    out->index_dip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameIndexDIP, c_min);
    out->index_tip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameIndexTip, c_min);

    out->middle_pip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameMiddlePIP, c_min);
    out->middle_dip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameMiddleDIP, c_min);
    out->middle_tip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameMiddleTip, c_min);

    out->ring_mcp = read_hand_pt(pts, VNHumanHandPoseObservationJointNameRingMCP, c_min);
    out->ring_pip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameRingPIP, c_min);
    out->ring_dip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameRingDIP, c_min);
    out->ring_tip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameRingTip, c_min);

    out->little_mcp = read_hand_pt(pts, VNHumanHandPoseObservationJointNameLittleMCP, c_min);
    out->little_pip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameLittlePIP, c_min);
    out->little_dip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameLittleDIP, c_min);
    out->little_tip = read_hand_pt(pts, VNHumanHandPoseObservationJointNameLittleTip, c_min);

    float sum_c = out->wrist.conf + out->middle_mcp.conf;
    int cnt_c = 2;
    if (out->index_mcp.valid) { sum_c += out->index_mcp.conf; cnt_c++; }
    if (out->ring_mcp.valid) { sum_c += out->ring_mcp.conf; cnt_c++; }
    if (out->little_mcp.valid) { sum_c += out->little_mcp.conf; cnt_c++; }
    out->conf = sum_c / (float)cnt_c;

    out->chirality = 0;
    if (@available(macOS 12.0, *)) {
        VNChirality ch = obs.chirality;
        if (ch == VNChiralityLeft) out->chirality = -1;
        else if (ch == VNChiralityRight) out->chirality = 1;
    }

    out->valid = 1;
}

API_AVAILABLE(macos(11.0))
static void process_frame_on_queue(CVPixelBufferRef pb) {
    if (!pb || !g_requests || !g_hand_req || !g_body_req) return;

    size_t width = CVPixelBufferGetWidth(pb);
    size_t height = CVPixelBufferGetHeight(pb);
    float aspect = (height > 0) ? ((float)width / (float)height) : (4.0f / 3.0f);

    VNImageRequestHandler *handler = [[VNImageRequestHandler alloc]
        initWithCVPixelBuffer:pb
                  orientation:kCGImagePropertyOrientationUp
                      options:@{}];
    NSError *err = nil;
    BOOL ok = [handler performRequests:g_requests error:&err];
    [handler release];
    if (!ok) return;

    float snap[CAM_TELEM_FLOATS];
    memset(snap, 0, sizeof(snap));
    g_frame_seq++;
    snap[0] = (float)CAM_LIVE;
    snap[1] = (float)g_frame_seq;

    // Body pose -> head, yaw/pitch, shoulders, and body wrists for hand side disambiguation.
    CamPt body_lw = {0, 0, 0, 0};
    CamPt body_rw = {0, 0, 0, 0};

    NSArray<VNHumanBodyPoseObservation *> *bodies = g_body_req.results;
    if (bodies && bodies.count > 0) {
        VNHumanBodyPoseObservation *body = [bodies objectAtIndex:0];
        NSError *berr = nil;
        NSDictionary<VNHumanBodyPoseObservationJointName, VNRecognizedPoint *> *bpts =
            [body recognizedPointsForJointsGroupName:VNHumanBodyPoseObservationJointsGroupNameAll error:&berr];
        if (bpts && !berr) {
            const float bmin = 0.25f;
            CamPt nose = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameNose, bmin);
            CamPt leye = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameLeftEye, bmin);
            CamPt reye = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameRightEye, bmin);
            CamPt lear = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameLeftEar, bmin);
            CamPt rear = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameRightEar, bmin);
            CamPt lsh = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameLeftShoulder, bmin);
            CamPt rsh = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameRightShoulder, bmin);
            body_lw = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameLeftWrist, bmin);
            body_rw = read_body_pt(bpts, VNHumanBodyPoseObservationJointNameRightWrist, bmin);

            // Shoulders [7..10]: (mid_x, mid_y, width)
            float shoulder_w = 0.0f;
            if (lsh.valid && rsh.valid) {
                snap[7] = 0.5f * (lsh.x + rsh.x);
                snap[8] = 0.5f * (lsh.y + rsh.y);
                shoulder_w = hypotf(rsh.x - lsh.x, (rsh.y - lsh.y) / aspect);
                snap[9] = shoulder_w;
            }

            // Head [2..5]: (x, y, scale)
            float eye_span = 0.0f;
            float ear_span = 0.0f;
            float eye_mid_x = 0.0f, eye_mid_y = 0.0f;
            float ear_mid_x = 0.0f;
            int has_both_eyes = leye.valid && reye.valid;
            int has_both_ears = lear.valid && rear.valid;

            if (has_both_eyes) {
                eye_mid_x = 0.5f * (leye.x + reye.x);
                eye_mid_y = 0.5f * (leye.y + reye.y);
                eye_span = hypotf(reye.x - leye.x, (reye.y - leye.y) / aspect);
            }
            if (has_both_ears) {
                ear_mid_x = 0.5f * (lear.x + rear.x);
                ear_span = hypotf(rear.x - lear.x, (rear.y - lear.y) / aspect);
            }

            if (has_both_eyes) {
                snap[2] = eye_mid_x;
                snap[3] = eye_mid_y;
            } else {
                float sx = 0.0f, sy = 0.0f;
                int sc = 0;
                CamPt fpts[5] = {nose, leye, reye, lear, rear};
                for (int i = 0; i < 5; i++) {
                    if (fpts[i].valid) { sx += fpts[i].x; sy += fpts[i].y; sc++; }
                }
                if (sc > 0) {
                    snap[2] = sx / (float)sc;
                    snap[3] = sy / (float)sc;
                }
            }

            if (eye_span > 0.005f) {
                snap[4] = eye_span;
            } else if (ear_span > 0.01f) {
                snap[4] = ear_span * 0.5f;
            } else if (shoulder_w > 0.02f) {
                snap[4] = shoulder_w * 0.22f;
            }

            // Head yaw [5]: positive = user turns head LEFT (nose.x < eye_mid.x in mirrored selfie coords)
            if (nose.valid) {
                float yaw_sum = 0.0f;
                float yaw_w = 0.0f;
                if (has_both_eyes && eye_span > 0.008f) {
                    float yaw_eyes = atan2f(eye_mid_x - nose.x, eye_span * 0.85f);
                    yaw_sum += yaw_eyes * 0.55f;
                    yaw_w += 0.55f;
                }
                if (has_both_ears && ear_span > 0.015f) {
                    float ratio = clampf((ear_mid_x - nose.x) / (0.5f * ear_span), -0.95f, 0.95f);
                    float yaw_ears = asinf(ratio);
                    yaw_sum += yaw_ears * 0.45f;
                    yaw_w += 0.45f;
                }
                if (yaw_w > 0.0f) {
                    snap[5] = clampf(yaw_sum / yaw_w, -1.2f, 1.2f);
                } else if (reye.valid && !leye.valid && snap[4] > 0.005f) {
                    snap[5] = clampf(atan2f(reye.x - nose.x, snap[4] * 0.85f), -1.2f, 1.2f);
                } else if (leye.valid && !reye.valid && snap[4] > 0.005f) {
                    snap[5] = clampf(atan2f(leye.x - nose.x, snap[4] * 0.85f), -1.2f, 1.2f);
                }
            }

            // Head pitch [6]: positive = look up (nose moves upward toward eye line), negative = look down
            if (nose.valid && has_both_eyes && eye_span > 0.008f) {
                float eye_dist_y_units = eye_span * aspect;
                float rel_y = (nose.y - eye_mid_y) / eye_dist_y_units;
                snap[6] = clampf((rel_y + 0.52f) * 1.15f, -1.0f, 1.0f);
            }
        }
    }

    // Hand pose -> up to 2 hands assigned uniquely to LEFT (slot 0) and RIGHT (slot 1).
    NSArray<VNHumanHandPoseObservation *> *hands = g_hand_req.results;
    HandData parsed[2];
    int n_hands = 0;
    if (hands) {
        NSUInteger count = hands.count;
        for (NSUInteger i = 0; i < count && n_hands < 2; i++) {
            extract_hand([hands objectAtIndex:i], &parsed[n_hands]);
            if (parsed[n_hands].valid) n_hands++;
        }
    }

    int left_idx = -1;
    int right_idx = -1;

    if (n_hands == 1) {
        int side = -1; // 0 = left, 1 = right
        if (body_lw.valid && body_rw.valid) {
            float dL = pt_dist(parsed[0].wrist, body_lw, aspect);
            float dR = pt_dist(parsed[0].wrist, body_rw, aspect);
            if (fminf(dL, dR) < 0.28f && fabsf(dL - dR) > 0.03f) {
                side = (dL < dR) ? 0 : 1;
            }
        } else if (body_lw.valid && pt_dist(parsed[0].wrist, body_lw, aspect) < 0.20f) {
            side = 0;
        } else if (body_rw.valid && pt_dist(parsed[0].wrist, body_rw, aspect) < 0.20f) {
            side = 1;
        }
        if (side < 0 && parsed[0].chirality != 0) {
            side = (parsed[0].chirality < 0) ? 0 : 1;
        }
        if (side < 0) {
            side = (parsed[0].wrist.x < 0.5f) ? 0 : 1;
        }
        if (side == 0) left_idx = 0;
        else right_idx = 0;
    } else if (n_hands == 2) {
        int assign_a = -1; // 1 => (0->L, 1->R), 0 => (0->R, 1->L)
        if (body_lw.valid && body_rw.valid) {
            float costA = pt_dist(parsed[0].wrist, body_lw, aspect) + pt_dist(parsed[1].wrist, body_rw, aspect);
            float costB = pt_dist(parsed[0].wrist, body_rw, aspect) + pt_dist(parsed[1].wrist, body_lw, aspect);
            if (fminf(costA, costB) < 0.60f && fabsf(costA - costB) > 0.03f) {
                assign_a = (costA <= costB) ? 1 : 0;
            }
        }
        if (assign_a < 0) {
            int c0 = parsed[0].chirality;
            int c1 = parsed[1].chirality;
            if (c0 != 0 && c0 == -c1) {
                assign_a = (c0 < 0) ? 1 : 0;
            } else if (c0 != 0 && c1 == 0) {
                assign_a = (c0 < 0) ? 1 : 0;
            } else if (c1 != 0 && c0 == 0) {
                assign_a = (c1 > 0) ? 1 : 0;
            }
        }
        if (assign_a < 0) {
            assign_a = (parsed[0].wrist.x <= parsed[1].wrist.x) ? 1 : 0;
        }
        if (assign_a) {
            left_idx = 0;
            right_idx = 1;
        } else {
            left_idx = 1;
            right_idx = 0;
        }
    }

    if (left_idx >= 0) write_hand_telemetry(&snap[10], &parsed[left_idx], 0, aspect);
    if (right_idx >= 0) write_hand_telemetry(&snap[25], &parsed[right_idx], 1, aspect);

    os_unfair_lock_lock(&g_lock);
    if (g_want_on && g_status == CAM_LIVE) {
        memcpy(g_telem, snap, sizeof(g_telem));
    }
    os_unfair_lock_unlock(&g_lock);
}

@interface BonesVisionDelegate : NSObject <AVCaptureVideoDataOutputSampleBufferDelegate>
@end

@implementation BonesVisionDelegate
- (void)captureOutput:(AVCaptureOutput *)output
didOutputSampleBuffer:(CMSampleBufferRef)sampleBuffer
       fromConnection:(AVCaptureConnection *)connection {
    (void)output;
    (void)connection;
    @autoreleasepool {
        os_unfair_lock_lock(&g_lock);
        int active = (g_want_on && g_status == CAM_LIVE);
        os_unfair_lock_unlock(&g_lock);
        if (!active) return;

        if (@available(macOS 11.0, *)) {
            CVPixelBufferRef pb = CMSampleBufferGetImageBuffer(sampleBuffer);
            if (pb) process_frame_on_queue(pb);
        }
    }
}
@end

static void teardown_session_on_queue(void) {
    if (g_output) {
        [g_output setSampleBufferDelegate:nil queue:NULL];
        [g_output release];
        g_output = nil;
    }
    if (g_session) {
        if ([g_session isRunning]) {
            [g_session stopRunning];
        }
        [g_session release];
        g_session = nil;
    }
    if (g_delegate) {
        [g_delegate release];
        g_delegate = nil;
    }
    if (g_requests) {
        [g_requests release];
        g_requests = nil;
    }
    if (@available(macOS 11.0, *)) {
        if (g_hand_req) {
            [g_hand_req release];
            g_hand_req = nil;
        }
        if (g_body_req) {
            [g_body_req release];
            g_body_req = nil;
        }
    }
}

static void start_session_on_queue(void) {
    @autoreleasepool {
        os_unfair_lock_lock(&g_lock);
        int want = g_want_on;
        os_unfair_lock_unlock(&g_lock);
        if (!want) {
            teardown_session_on_queue();
            return;
        }
        if (g_session && [g_session isRunning]) {
            os_unfair_lock_lock(&g_lock);
            if (g_want_on) {
                g_status = CAM_LIVE;
                g_telem[0] = (float)CAM_LIVE;
            }
            os_unfair_lock_unlock(&g_lock);
            return;
        }

        teardown_session_on_queue();

        if (@available(macOS 11.0, *)) {
            AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera
                                                                         mediaType:AVMediaTypeVideo
                                                                          position:AVCaptureDevicePositionFront];
            if (!device) {
                device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
            }
            if (!device) {
                os_unfair_lock_lock(&g_lock);
                g_status = CAM_UNAVAILABLE;
                memset(g_telem, 0, sizeof(g_telem));
                g_telem[0] = (float)CAM_UNAVAILABLE;
                os_unfair_lock_unlock(&g_lock);
                return;
            }

            NSError *err = nil;
            AVCaptureDeviceInput *input = [AVCaptureDeviceInput deviceInputWithDevice:device error:&err];
            if (!input || err) {
                os_unfair_lock_lock(&g_lock);
                g_status = CAM_UNAVAILABLE;
                memset(g_telem, 0, sizeof(g_telem));
                g_telem[0] = (float)CAM_UNAVAILABLE;
                os_unfair_lock_unlock(&g_lock);
                return;
            }

            AVCaptureSession *session = [[AVCaptureSession alloc] init];
            [session beginConfiguration];
            if ([session canSetSessionPreset:AVCaptureSessionPreset640x480]) {
                session.sessionPreset = AVCaptureSessionPreset640x480;
            } else if ([session canSetSessionPreset:AVCaptureSessionPresetMedium]) {
                session.sessionPreset = AVCaptureSessionPresetMedium;
            }

            if (![session canAddInput:input]) {
                [session commitConfiguration];
                [session release];
                os_unfair_lock_lock(&g_lock);
                g_status = CAM_UNAVAILABLE;
                memset(g_telem, 0, sizeof(g_telem));
                g_telem[0] = (float)CAM_UNAVAILABLE;
                os_unfair_lock_unlock(&g_lock);
                return;
            }
            [session addInput:input];

            AVCaptureVideoDataOutput *output = [[AVCaptureVideoDataOutput alloc] init];
            output.alwaysDiscardsLateVideoFrames = YES;

            NSArray<NSNumber *> *fmts = output.availableVideoCVPixelFormatTypes;
            if ([fmts containsObject:@(kCVPixelFormatType_420YpCbCr8BiPlanarFullRange)]) {
                output.videoSettings = @{(id)kCVPixelBufferPixelFormatTypeKey: @(kCVPixelFormatType_420YpCbCr8BiPlanarFullRange)};
            } else if ([fmts containsObject:@(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)]) {
                output.videoSettings = @{(id)kCVPixelBufferPixelFormatTypeKey: @(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)};
            } else if ([fmts containsObject:@(kCVPixelFormatType_32BGRA)]) {
                output.videoSettings = @{(id)kCVPixelBufferPixelFormatTypeKey: @(kCVPixelFormatType_32BGRA)};
            }

            BonesVisionDelegate *delegate = [[BonesVisionDelegate alloc] init];
            [output setSampleBufferDelegate:delegate queue:g_queue];

            if (![session canAddOutput:output]) {
                [output setSampleBufferDelegate:nil queue:NULL];
                [session commitConfiguration];
                [output release];
                [delegate release];
                [session release];
                os_unfair_lock_lock(&g_lock);
                g_status = CAM_UNAVAILABLE;
                memset(g_telem, 0, sizeof(g_telem));
                g_telem[0] = (float)CAM_UNAVAILABLE;
                os_unfair_lock_unlock(&g_lock);
                return;
            }
            [session addOutput:output];
            [session commitConfiguration];

            g_hand_req = [[VNDetectHumanHandPoseRequest alloc] init];
            g_hand_req.maximumHandCount = 2;
            g_body_req = [[VNDetectHumanBodyPoseRequest alloc] init];
            g_requests = [[NSArray alloc] initWithObjects:g_hand_req, g_body_req, nil];
            g_session = session;
            g_output = output;
            g_delegate = delegate;

            [g_session startRunning];

            os_unfair_lock_lock(&g_lock);
            if (g_want_on && [g_session isRunning]) {
                g_status = CAM_LIVE;
                g_telem[0] = (float)CAM_LIVE;
            } else if (!g_want_on) {
                g_status = CAM_OFF;
                memset(g_telem, 0, sizeof(g_telem));
            } else {
                g_status = CAM_UNAVAILABLE;
                memset(g_telem, 0, sizeof(g_telem));
                g_telem[0] = (float)CAM_UNAVAILABLE;
            }
            os_unfair_lock_unlock(&g_lock);

            if (!g_want_on || ![g_session isRunning]) {
                teardown_session_on_queue();
            }
        } else {
            os_unfair_lock_lock(&g_lock);
            g_status = CAM_UNAVAILABLE;
            memset(g_telem, 0, sizeof(g_telem));
            g_telem[0] = (float)CAM_UNAVAILABLE;
            os_unfair_lock_unlock(&g_lock);
        }
    }
}

int32_t bones_plat_cam_open(uint32_t on) {
    if (is_headless_env()) {
        os_unfair_lock_lock(&g_lock);
        g_want_on = 0;
        g_status = CAM_UNAVAILABLE;
        memset(g_telem, 0, sizeof(g_telem));
        g_telem[0] = (float)CAM_UNAVAILABLE;
        os_unfair_lock_unlock(&g_lock);
        return -1;
    }

    ensure_queue();

    if (!on) {
        os_unfair_lock_lock(&g_lock);
        g_want_on = 0;
        g_status = CAM_OFF;
        memset(g_telem, 0, sizeof(g_telem));
        os_unfair_lock_unlock(&g_lock);
        dispatch_async(g_queue, ^{
            @autoreleasepool {
                teardown_session_on_queue();
            }
        });
        return 0;
    }

    @autoreleasepool {
        if (@available(macOS 11.0, *)) {
            os_unfair_lock_lock(&g_lock);
            if (g_want_on && g_status == CAM_LIVE) {
                os_unfair_lock_unlock(&g_lock);
                return 1;
            }
            if (g_want_on && g_status == CAM_STARTING) {
                os_unfair_lock_unlock(&g_lock);
                return 0;
            }
            g_want_on = 1;
            os_unfair_lock_unlock(&g_lock);

            AVAuthorizationStatus auth = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
            if (auth == AVAuthorizationStatusDenied || auth == AVAuthorizationStatusRestricted) {
                os_unfair_lock_lock(&g_lock);
                g_want_on = 0;
                g_status = CAM_UNAVAILABLE;
                memset(g_telem, 0, sizeof(g_telem));
                g_telem[0] = (float)CAM_UNAVAILABLE;
                os_unfair_lock_unlock(&g_lock);
                return -1;
            }

            if (auth == AVAuthorizationStatusNotDetermined) {
                int should_request = 0;
                os_unfair_lock_lock(&g_lock);
                g_status = CAM_STARTING;
                g_telem[0] = (float)CAM_STARTING;
                if (!g_perm_requested) {
                    g_perm_requested = 1;
                    should_request = 1;
                }
                os_unfair_lock_unlock(&g_lock);

                if (should_request) {
                    [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
                        os_unfair_lock_lock(&g_lock);
                        g_perm_requested = 0;
                        int still_want = g_want_on;
                        if (!granted && still_want) {
                            g_want_on = 0;
                            g_status = CAM_UNAVAILABLE;
                            memset(g_telem, 0, sizeof(g_telem));
                            g_telem[0] = (float)CAM_UNAVAILABLE;
                        }
                        os_unfair_lock_unlock(&g_lock);

                        if (granted && still_want) {
                            dispatch_async(g_queue, ^{
                                start_session_on_queue();
                            });
                        }
                    }];
                }
                return 0;
            }

            // AVAuthorizationStatusAuthorized
            os_unfair_lock_lock(&g_lock);
            g_status = CAM_STARTING;
            g_telem[0] = (float)CAM_STARTING;
            os_unfair_lock_unlock(&g_lock);

            dispatch_async(g_queue, ^{
                start_session_on_queue();
            });
            return 0;
        } else {
            os_unfair_lock_lock(&g_lock);
            g_want_on = 0;
            g_status = CAM_UNAVAILABLE;
            memset(g_telem, 0, sizeof(g_telem));
            g_telem[0] = (float)CAM_UNAVAILABLE;
            os_unfair_lock_unlock(&g_lock);
            return -1;
        }
    }
}

int32_t bones_plat_cam_read(float *out, size_t n) {
    if (is_headless_env()) {
        if (out && n > 0) {
            size_t cnt = n < CAM_TELEM_FLOATS ? n : CAM_TELEM_FLOATS;
            memset(out, 0, cnt * sizeof(float));
            out[0] = (float)CAM_UNAVAILABLE;
        }
        return -1;
    }

    float snap[CAM_TELEM_FLOATS];
    int32_t status;
    os_unfair_lock_lock(&g_lock);
    status = g_status;
    memcpy(snap, g_telem, sizeof(snap));
    os_unfair_lock_unlock(&g_lock);

    if (out && n > 0) {
        size_t cnt = n < CAM_TELEM_FLOATS ? n : CAM_TELEM_FLOATS;
        memcpy(out, snap, cnt * sizeof(float));
    }

    if (status == CAM_LIVE) return 1;
    if (status == CAM_UNAVAILABLE) return -1;
    return 0;
}
