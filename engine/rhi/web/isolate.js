// A service worker that lets pages share memory between threads on a host that sends no headers for it, such as GitHub Pages.
// It adds two headers to pages and touches nothing else: files, films and sounds go past it. It works from the second visit on.
// In a frame of another site those two are worth nothing unless that site sends them, too. There host.js asks for `isolate.js?framed`, and another header isolates
// the frame alone. It lets scripts of the portal in, which the two would keep out, but without the player's cookies.
const framed = location.search === '?framed'
addEventListener('install', () => skipWaiting()); addEventListener('activate', e => e.waitUntil(clients.claim()))
addEventListener('fetch', e => { if (e.request.mode !== 'navigate') return
  e.respondWith(fetch(e.request).then(r => { if (r.type === 'opaqueredirect' || !r.status) return r // a redirect is the browser's to follow
    const h = new Headers(r.headers); if (framed && e.request.destination === 'iframe') h.set('Document-Isolation-Policy', 'isolate-and-credentialless')
    else { h.set('Cross-Origin-Opener-Policy', 'same-origin'); h.set('Cross-Origin-Embedder-Policy', 'require-corp') }
    return new Response(r.body, { status: r.status, statusText: r.statusText, headers: h }) })) })
