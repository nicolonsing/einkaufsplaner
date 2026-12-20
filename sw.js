/* Service Worker: hält die App-Dateien vor, damit sie auch ohne Internet startet.
   VERSION setzt werkzeug/veroeffentlichen.rb bei jeder Änderung neu. Eine neue Version lädt im Hintergrund
   und wird erst aktiv, wenn man in der App auf "Neu laden" tippt oder sie ganz geschlossen war. */
const VERSION = 'eb86572282';
const PRAEFIX = 'einkaufsplaner-';
const DATEIEN = ['index.html', 'manifest.json', 'bls.json', 'lib/zxing.min.js', 'icons/icon-192.png', 'icons/apple-touch-icon.png'];

self.addEventListener('install', (ev) => {
  ev.waitUntil((async () => {
    const cache = await caches.open(PRAEFIX + VERSION);
    // ?v= umgeht alte Zwischenspeicher auf dem Weg; fehlt eine Datei, bleibt die bisherige Version aktiv
    await Promise.all(DATEIEN.map(async (d) => {
      const a = await fetch(`${d}?v=${VERSION}`, { cache: 'reload' });
      if (!a.ok) throw new Error(`${d}: ${a.status}`);
      await cache.put(d, a);
    }));
  })());
});

self.addEventListener('activate', (ev) => {
  ev.waitUntil((async () => {
    for (const k of await caches.keys()) if (k.startsWith(PRAEFIX) && k !== PRAEFIX + VERSION) await caches.delete(k);
    await self.clients.claim();
  })());
});

self.addEventListener('message', (ev) => { if (ev.data === 'uebernehmen') self.skipWaiting(); });

self.addEventListener('fetch', (ev) => {
  const url = new URL(ev.request.url);
  // Open Food Facts und Produktbilder gehen immer direkt ins Netz; ohne Netz sucht die App in ihren gemerkten Produkten
  if (ev.request.method !== 'GET' || url.origin !== location.origin) return;
  // Nur die App selbst kommt aus dem Speicher; andere Seiten (z. B. design.html) direkt aus dem Netz
  if (ev.request.mode === 'navigate' && !/\/(index\.html)?$/.test(url.pathname)) return;
  ev.respondWith((async () => {
    const cache = await caches.open(PRAEFIX + VERSION);
    const da = ev.request.mode === 'navigate' ? await cache.match('index.html') : await cache.match(ev.request, { ignoreSearch: true });
    return da || fetch(ev.request);
  })());
});
