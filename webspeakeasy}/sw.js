/* Service worker: deja que Speakeasy web siga funcionando sin internet una vez
 * que se cargó una vez. No reemplaza el modo conectado (window.claude): solo
 * cachea el "shell" de la app y el contenido JSON para que, sin red, la app
 * siga abriendo y mostrando lecciones/abecedarios/teoría ya vistos.
 *
 * Sube CACHE_VERSION cuando cambie el contenido de verdad (nuevo idioma,
 * nueva lección) para forzar a los navegadores a descartar la caché vieja.
 */
const CACHE_VERSION = "v1";
const CACHE_NAME = `speakeasy-${CACHE_VERSION}`;

const PRECACHE_URLS = [
  "./",
  "index.html",
  "app.js",
  "data/ja/cuentos.json",
  "data/ja/expresiones.json",
  "data/ja/kana/hiragana.json",
  "data/ja/kana/hiragana_yoon.json",
  "data/ja/kana/katakana.json",
  "data/ja/kana/katakana_yoon.json",
  "data/ja/kanji/kanji_n5_01.json",
  "data/ja/kanji/kanji_n5_02.json",
  "data/ja/kanji/kanji_n5_03.json",
  "data/ja/lessons/01.json",
  "data/ja/lessons/02.json",
  "data/ja/lessons/03.json",
  "data/ja/lessons/04.json",
  "data/ja/lessons/05.json",
  "data/ja/lessons/06.json",
  "data/ja/lessons/07.json",
  "data/ja/lessons/08.json",
  "data/ja/lessons/09.json",
  "data/ja/lessons/10.json",
  "data/ja/lessons/11.json",
  "data/ja/lessons/12.json",
  "data/ja/strokes.json",
  "data/ja/teoria/desu-ka.json",
  "data/ja/teoria/indice.json",
  "data/ja/teoria/particulas-mo-no-to.json",
  "data/ja/teoria/particulas-wa-ga.json",
  "data/ja/teoria/particulas-wo-ni-de.json",
  "data/ja/teoria/verbos-masu.json",
  "data/ko/expresiones.json",
  "data/ko/kana/hangul.json",
  "data/ko/lessons/01.json",
  "data/ko/lessons/02.json",
  "data/ko/lessons/03.json",
  "data/ko/teoria/indice.json",
  "data/ko/teoria/particulas-eun-neun.json",
  "data/zh/expresiones.json",
  "data/zh/kana/hanzi.json",
  "data/zh/lessons/01.json",
  "data/zh/lessons/02.json",
  "data/zh/teoria/indice.json",
  "data/zh/teoria/tonos.json",
];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches
      .open(CACHE_NAME)
      // Si alguno falla (p. ej. un archivo nuevo que todavía no existe en este
      // despliegue), no se cae todo el precaching: se intenta uno por uno.
      .then((cache) =>
        Promise.all(
          PRECACHE_URLS.map((url) =>
            cache.add(url).catch((err) => console.warn("sw: no se pudo precachear", url, err))
          )
        )
      )
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((names) =>
        Promise.all(names.filter((n) => n !== CACHE_NAME).map((n) => caches.delete(n)))
      )
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", (event) => {
  const req = event.request;
  if (req.method !== "GET") return;

  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return; // fuentes de Google, etc.: sin tocar

  event.respondWith(
    caches.match(req).then((cached) => {
      if (cached) return cached;
      return fetch(req)
        .then((res) => {
          if (res.ok) {
            const copy = res.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(req, copy));
          }
          return res;
        })
        .catch(() => {
          // Sin red y sin copia en caché. Para una navegación (abrir la app),
          // al menos devolver el shell ya cacheado es mejor que un error roto.
          if (req.mode === "navigate") return caches.match("index.html");
          return Response.error();
        });
    })
  );
});
