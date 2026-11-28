// Ketty Life Simulator – offline cache for the installed app.
// Always network first: when the phone is online it gets the newest game; offline it falls back to the last copy.
// The build script rewrites VERSION on every build, so phones replace the old cache.
const VERSION = 'keety-20261128192752';
const FILES = ['./', './index.html', './hra/', './hra/index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png', './apple-touch-icon.png', './keety.webp'];
self.addEventListener('install', e => { e.waitUntil(caches.open(VERSION).then(c => c.addAll(FILES)).catch(() => {})); self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== VERSION).map(k => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== location.origin) return;
  e.respondWith(
    fetch(req, { cache: 'no-store' })
      .then(r => { if (r.ok) { const c = r.clone(); caches.open(VERSION).then(ca => ca.put(req, c)); } return r; })
      .catch(() => caches.match(req, { ignoreSearch: true }))
  );
});
