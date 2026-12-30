// No-op webcam + hand tracking stubs for platforms without Apple Vision.
#include <stddef.h>
#include <stdint.h>
#include <string.h>

int32_t bones_plat_cam_open(uint32_t on) {
    (void)on;
    return -1;
}

int32_t bones_plat_cam_read(float *out, size_t n) {
    if (out && n > 0) {
        size_t cnt = n < 40 ? n : 40;
        memset(out, 0, cnt * sizeof(float));
        out[0] = -1.0f;
    }
    return -1;
}
