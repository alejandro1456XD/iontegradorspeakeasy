# Speakeasy Web

Companion web de [Speakeasy](../speakeasyMovil): la misma ruta de estudio (abecedarios, lecciones,
teoría, vocabulario, coloquial) más repaso espaciado (SRS tipo Leitner), progreso con XP/racha/
calendario/logros, y comunidades de estudio. Japonés, coreano y chino.

Es una SPA de JavaScript vanilla, sin framework ni paso de build: `index.html` + `app.js` +
`data/<idioma>/...json`. Las rutas son por hash (`#practica`, `#comunidades`, etc.).

## Cómo correrla en local

No necesita instalación ni `npm install` para solo verla: es HTML/JS estático. Basta con servirla
con cualquier servidor estático (abrir `index.html` directo con `file://` no funciona, porque el
navegador bloquea las peticiones `fetch` a los JSON de `data/`). Dos formas:

- **Live Server de VS Code** (como se usó durante el desarrollo): clic derecho en `index.html` →
  "Open with Live Server". Por defecto en `http://127.0.0.1:5500`.
- **El servidor estático que ya trae el repo** (sin dependencias, usado también por las pruebas):
  ```
  node tests/static-server.js
  ```
  Sirve en `http://localhost:4173`.

### Modo local vs. modo conectado

La app intenta usar `window.claude.use('db')` y `window.claude.use('user')`, las capacidades que
ofrece el runtime de artefactos de claude.ai, para sincronizar progreso y habilitar comunidades.
Fuera de ese runtime (Live Server, el servidor de pruebas, o cualquier hosting normal),
`window.claude` no existe, así que la app cae automáticamente a **modo local**: progreso guardado
en `localStorage`, sin comunidades. Esto es intencional, no un bug — así es como se prueba y se
desarrolla fuera de claude.ai.

### Soporte offline

Un service worker (`sw.js`) cachea el shell de la app (`index.html`, `app.js`) y todo el contenido
JSON de `data/` la primera vez que se abre con red. Después de esa primera carga, la app sigue
funcionando sin internet: útil sobre todo si el wifi falla durante una demo en vivo. No cachea nada
de `window.claude` (comunidades, sincronización), que de todas formas solo existe con red.

Si cambias contenido de `data/` y quieres que quienes ya la abrieron antes vean la versión nueva sin
tener que borrar su caché a mano, sube `CACHE_VERSION` en `sw.js`.

## Pruebas automáticas (Playwright)

```
npm install
npx playwright install        # descarga los navegadores la primera vez
npm test                      # corre todo en chromium y en emulación de Pixel 7
npm run test:headed           # con el navegador visible
npm run test:ui               # modo interactivo de Playwright
npm run test:report           # abre el último reporte HTML
```

Las pruebas levantan su propio servidor (`npm run serve`, puerto 4173) automáticamente — no hace
falta tenerlo corriendo antes. Viven en `tests/`, organizadas por tema: navegación, onboarding,
práctica/quiz, repaso espaciado, vocabulario, control de acceso, integridad de datos, resiliencia,
tema visual/accesibilidad.

## Estructura

```
index.html          Marcado y estilos (sin hoja de CSS aparte)
app.js               Toda la lógica de la SPA
sw.js                Service worker: soporte offline (ver arriba)
data/<idioma>/...    Contenido: kana/hanzi, lecciones, teoría, expresiones, cuentos (solo ja)
tests/               Pruebas Playwright + servidor estático de pruebas
Jenkinsfile          Pipeline de CI (instala deps, instala Chromium, corre las pruebas)
```

## Limitaciones conocidas

- Las comunidades (publicar, comentar, moderar) solo funcionan dentro del runtime de claude.ai,
  que es quien de verdad impone los permisos de lectura/escritura. El control de acceso que se ve
  en la interfaz (ocultar botones según el rol) es una ayuda de UX, no la medida de seguridad real:
  esa vive en el backend de la plataforma y no está en este repositorio.
- El soporte offline solo cubre lo que ya se precachea (shell + contenido JSON de `data/`); no
  cachea las fuentes de Google Fonts, así que sin red el texto cae a una fuente del sistema.
- El contenido de coreano y chino es mucho más reducido que el de japonés (ver conteos en cada
  `data/<idioma>/`), y no ha sido revisado por hablantes nativos.
