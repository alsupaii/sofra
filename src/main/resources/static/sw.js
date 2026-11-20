/*
 * Sofra service worker (PWA). Kural (konsey 10.11): yalnız değişmeyen kabuk önbelleğe girer.
 * Sayfalar (HTML) hiç önbelleğe girmez, çünkü fiyat içerirler. Eski bir fiyat yanlış bir sayıdır.
 * İnternet yoksa sayfa yerine "çevrimdışı" ekranı gelir.
 */
var CACHE = 'sofra-kabuk-v3';
var SHELL = ['/offline.html', '/css/sofra.css', '/js/sofra.js', '/icons.svg', '/manifest.json',
  '/img/app/sofra-192.png', '/img/recipes/bekliyor.svg'];

self.addEventListener('install', function (event) {
  event.waitUntil(caches.open(CACHE).then(function (c) { return c.addAll(SHELL); }).then(function () {
    return self.skipWaiting();
  }));
});

self.addEventListener('activate', function (event) {
  event.waitUntil(caches.keys().then(function (keys) {
    return Promise.all(keys.filter(function (k) { return k !== CACHE; }).map(function (k) { return caches.delete(k); }));
  }).then(function () { return self.clients.claim(); }));
});

function isShell(url) {
  return url.origin === self.location.origin &&
    (/^\/(css|js|fonts)\//.test(url.pathname) || url.pathname === '/icons.svg' || url.pathname.indexOf('/img/app/') === 0);
}

self.addEventListener('fetch', function (event) {
  var req = event.request;
  if (req.method !== 'GET') { return; }
  var url = new URL(req.url);
  if (req.mode === 'navigate') {
    // Sayfa: her zaman ağdan. Ağ yoksa çevrimdışı ekranı.
    event.respondWith(fetch(req).catch(function () { return caches.match('/offline.html'); }));
    return;
  }
  if (isShell(url)) {
    // Kabuk: önce önbellek, yoksa ağdan alıp önbelleğe koy.
    event.respondWith(caches.match(req).then(function (hit) {
      return hit || fetch(req).then(function (res) {
        var copy = res.clone();
        caches.open(CACHE).then(function (c) { c.put(req, copy); });
        return res;
      });
    }));
  }
});
