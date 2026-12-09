# Plan de Desarrollo — Speakeasy (Fase 1: Análisis y Plan)

**Fecha de este análisis:** 2026-12-04. **Defensa estimada:** ~2026-12-11 (una semana desde hoy; ajustar si la fecha real es otra).

## Progreso — Día 1 (2026-12-04)

Se completó una primera tanda de tareas del Nivel 1 (Mínimo indispensable) que no dependían de las preguntas abiertas de §8 (dispositivo Android, encuesta SUS, revisor nativo, fecha exacta). Todo verificado ejecutando los comandos reales, no solo leído:

- **T1.1 — Control de versiones en la app móvil:** `git init` + primer commit en `speakeasyMovil/` (211 archivos, commit `c386831`). Ya no depende de un único checkout sin respaldo.
- **T1.3 — Test obsoleto corregido:** `test/widget_test.dart` ya no busca "¡Hola!"; verifica el texto real de la bienvenida ("Speakeasy" / "¿Qué idioma quieres aprender?"). `flutter test` → **14/14 pasan** (antes 13/14).
- **H3/T1.2 — Bug real de romaji duplicado corregido:** en `webspeakeasy}/app.js`, el quiz de práctica excluía las opciones incorrectas solo por carácter, no por romaji. Varios kana comparten romaji (つ/っ, じ/ぢ, ず/づ), así que en el modo "romaji → carácter" podían aparecer dos opciones distintas sin ninguna pista de cuál era "la" correcta — y eso rompía de verdad `practice-quiz.spec.js` en mobile-chrome de forma intermitente. Se corrigió el filtro en `app.js` y el oráculo de los tests (`tests/helpers.js`, `tests/practice-quiz.spec.js`), que asumía incorrectamente una relación 1 a 1 entre romaji y carácter. **Verificado con 4 corridas completas de `npx playwright test` (118/118 cada vez) y 3 corridas adicionales del test específico que fallaba, todas en verde.**
- **H12 — Limpieza de datos muertos:** borradas las carpetas duplicadas `data/lessons`, `data/kana`, `data/kanji`, `data/teoria`, `data/strokes.json` en la raíz de `webspeakeasy}/data/` (eran copias idénticas de `data/ja/...`, sin ninguna referencia).
- **H17/H18 — Limpieza de la app móvil:** quitadas `bdd_widget_test` y `build_runner` de `pubspec.yaml` (sin uso) y eliminada `assets/content/ho2/` (carpeta vacía huérfana). `flutter analyze` sigue en los mismos 5 avisos de bajo riesgo de antes (ninguno nuevo, ninguno roto).
- Se hizo un commit local en `webspeakeasy}/` con estos cambios (commit `d89f3e1`, **no se hizo push** al remoto de GitHub — eso requiere tu confirmación explícita).

### Progreso — Día 1, segunda tanda (mismo día)

- **T1.7 — Mensajes de error amigables:** nuevo widget `ContentErrorView` (`lib/core/widgets/content_error_view.dart`) que reemplaza, en 5 pantallas (`lesson_content_page.dart`, `kana_page.dart`, `stories_page.dart`, `theory_page.dart`, `theory_topic_page.dart`), el texto técnico crudo de Dart (`snapshot.error`) por un mensaje en español. El detalle técnico solo se imprime en la consola de desarrollo. Con 2 tests nuevos que verifican que no se filtra texto como "FormatException" a la pantalla.
- Limpieza de los avisos restantes de `flutter analyze`: migrado `speech_service.dart` de los parámetros deprecados de `speech_to_text` (`localeId`/`listenFor`/`pauseFor`) a `SpeechListenOptions`, y quitado un import innecesario en un test. De 5 avisos originales quedó solo 1 (de estilo, sin riesgo).
- **T1.6 — `applicationId` reemplazado:** de `com.example.speakeasy` (el valor por defecto, nunca personalizado) a `com.speakeasy.app`.
- **T1.5 — Firma de release propia:** generado un keystore (`android/key.properties` y `android/*.keystore`, ambos **excluidos de git**, confirmado con `git check-ignore`) y configurado en `build.gradle.kts`, con fallback automático a la firma de debug si `key.properties` no existe (para que `flutter run --release` siga funcionando en otra máquina sin configurar nada).
  **Verificado compilando de verdad:** `flutter build apk --release` generó un APK de 47.1 MB; `aapt dump badging` confirma `package: name='com.speakeasy.app'`; `apksigner verify --print-certs` confirma que la huella SHA-256 del certificado es la del keystore propio (CN=Speakeasy), no la del certificado de depuración de Android.
- **T1.8 — Validación de comunidades endurecida en el cliente:** en `webspeakeasy}/app.js`, los límites de longitud de nombre/descripción de comunidad y de texto de publicaciones/comentarios ahora también se recortan en JavaScript justo antes de escribir a la base de datos, no solo vía el atributo HTML `maxlength` (que se podía editar desde el inspector del navegador sin tocar la consola de JS). Se documenta en el propio código que esto no sustituye reglas de seguridad del lado del servidor, que no viven en este repositorio. `npx playwright test` → 118/118 tras el cambio.
- **README nuevo para la web** (`webspeakeasy}/README.md`, no existía): cómo correrla en local, modo local vs. conectado a `window.claude`, cómo correr Playwright, estructura del repo y limitaciones conocidas.
- **H14 — Rename de `webspeakeasy}` a `webspeakeasy`: intentado 3 veces, bloqueado por el sistema de archivos** ("Device or resource busy" / "en uso", probablemente OneDrive sincronizando los commits recién hechos). Queda pendiente — puedes intentarlo tú manualmente cuando OneDrive termine de sincronizar (o renombrarla desde el Explorador de Windows), y avísame para actualizar cualquier referencia si hiciera falta (no la encontré, pero vale la pena confirmar después del rename).
- Dos commits más en `speakeasyMovil/` (`e14bc02`, `f25df5a`) y uno más en `webspeakeasy}/` (`7e7b219`). Ningún push al remoto de GitHub.

### Progreso — Día 1, tercera tanda (mismo día): T2.3 — repaso espaciado en la app móvil

Elegiste "Repaso espaciado en la app móvil" sobre la alternativa de offline-web (pregunta de §7/§5). Se portó el sistema Leitner de la web a Flutter:

- **Algoritmo idéntico al de `app.js`:** 6 cajas (0-5), intervalos `[0, 1, 2, 4, 8, 16]` días, `box = acertó ? min(5, box+1) : 1`. Implementado en `progress_store.dart` (`gradeReview`, `isReviewDue`, `reviewBox`), persistido junto al resto del progreso en `SharedPreferences` (clave nueva `srs`, por idioma, igual que todo lo demás en este store).
- **Alcance deliberadamente acotado a kana/hangul**, no a vocabulario de lecciones: la web repasa ambos porque tiene un único modelo de "carta"; en Flutter el vocabulario vive repartido en dos modelos de contenido distintos (lecciones estructuradas vs. expresiones coloquiales) y juntarlos hoy habría significado una función a medio terminar en vez de una completa. Documentado como limitación conocida en el `README.md` de la app y como comentario en `review_page.dart`, no escondido.
- **Pantalla nueva "Repasar"** (`lib/features/review/review_page.dart`): tarjeta que se voltea al tocarla (carácter → romaji + palabra de ejemplo + significado), botón de audio (reutiliza `SpeakButton`/TTS ya existente), calificación "Otra vez" / "Lo sé", tanda de hasta 15 tarjetas pendientes, pantalla de resultado con porcentaje. Agregada como 6ª pestaña de navegación y como tarjeta de acceso rápido en Inicio.
- `loadReviewPool()` reutiliza `kanaUnits` + `ContentRepository.loadKana` + `ProgressStore.isUnlocked` ya existentes: solo entran al repaso los caracteres de etapas que la persona ya desbloqueó, igual que en la web.
- **5 tests unitarios nuevos** (`test/review_srs_test.dart`): tarjeta nueva pendiente, acertar sube de caja y pospone la fecha, fallar vuelve a caja 1, la caja no pasa de 5, el avance persiste y se recupera al recargar. `flutter test` → 26/26 pasan (antes 21). `flutter analyze` sin avisos nuevos (sigue el mismo 1 preexistente de estilo).
- Commit local en `speakeasyMovil/` (`6b04711`). Ningún push al remoto de GitHub.

### Progreso — Día 1, cuarta tanda (mismo día): T3.3/H10 — soporte offline en la web

Preguntaste "ahora qué más podemos hacer" y, entre tres opciones que te di (offline en la web, reintentar el rename + limpieza, o exportar/importar progreso app↔web), elegiste offline en la web — la alternativa que no habías elegido para T2.3, ahora como seguro de demo:

- **`webspeakeasy}/sw.js` (nuevo):** service worker que precachea el shell (`index.html`, `app.js`) y los 41 archivos JSON de `data/ja|ko|zh/` la primera vez que se abre con red. Después de esa primera carga, la app sigue abriendo y mostrando contenido sin internet. Estrategia cache-first con relleno dinámico de caché para lo que no esté precacheado; las fuentes de Google (origen externo) se dejan pasar sin tocar.
- **Registro en `index.html`** protegido con feature-detection (`"serviceWorker" in navigator` + protocolo http/https): si corre dentro del artefacto de claude.ai (iframe en sandbox) y el registro falla o no existe la API, la app sigue funcionando normal, solo sin caché offline — no se cae nada.
- **No toca `window.claude`** (comunidades/sincronización): eso sigue necesitando red siempre, por diseño.
- **1 prueba Playwright nueva** en `tests/resilience.spec.js`: carga la app online (deja que el service worker se instale y tome control), la desconecta con `context.setOffline(true)`, recarga y confirma que el contenido (incluida una sección que carga JSON, "Teoría") sigue mostrándose. `npx playwright test` → **120/120** (antes 118; +1 prueba × 2 navegadores).
- README de la web actualizado con una sección "Soporte offline".
- Commit local en `webspeakeasy}/` (`36c1def`). Ningún push al remoto de GitHub (confirmado que el repo tiene un `origin` configurado y vamos 2+ commits adelante de él, sin haber hecho push).

**Quedó pendiente** (bloqueado por las preguntas de §8, o de mayor esfuerzo): T1.4 (probar en dispositivo real), T1.9 (deploy público real — necesita que decidas dónde), T1.10 (video de respaldo), el rename de H14, y el resto del Nivel 2 y 3 (T2.1 encuesta SUS, T2.4 revisión de contenido, T3.1/T3.2/T3.4/T3.5/T3.6).

**Metodología:** todo hallazgo está marcado como `[VERIFICADO]` (se ejecutó un comando real: `flutter analyze`, `flutter test`, `npx playwright test`, `node --check`, `git`, `diff`, `grep`, `find`), `[DEDUCIDO]` (se leyó el código y se razonó sobre su comportamiento, sin ejecutarlo) o `[SUPUESTO]` (no se pudo verificar en este entorno). No se modificó, creó ni borró ningún archivo del proyecto durante esta fase; solo se instalaron dependencias de solo-lectura (`flutter pub get`, `npm install`) necesarias para correr los análisis.

**No se encontraron en el repositorio** el informe, los diagramas UML ni el Test Plan que mencionas — no están en `speakeasyMovil/` ni en `webspeakeasy}/`. Por decisión tuya, el Paso 2 (brechas documentación-vs-código) queda **pendiente**: si me pasas esos archivos los reviso contra lo que encontré aquí.

---

## 1. Resumen ejecutivo

**Qué es:** Speakeasy es un ecosistema de dos partes — una app Flutter (Android) y una web vanilla-JS — para que hispanohablantes aprendan japonés, coreano y chino con foco en habla real (coloquial, diálogos, pronunciación), no solo gramática de manual. Japonés está completo en ambas plataformas; coreano es un esqueleto funcional con poco contenido; chino solo existe en la web (mínimo) y ni siquiera existe en la app.

**Estado real hoy (no el que el autor cree, sino el que se verificó):**
- El código **compila y pasa análisis estático limpio** en ambas plataformas. Esto es mejor de lo esperado — el miedo a "nunca se compiló, puede estar roto" no se confirmó a nivel de compilación/análisis.
- Pero **nunca se ejecutó en un dispositivo real** (no hay forma de verificarlo en este entorno) y hay un **bug de datos real y verificado** en la web (confusión romaji entre つ/っ) que además rompió un test automático de verdad.
- La app Flutter **no tiene control de versiones**. Si el teléfono/laptop donde vive el único checkout falla antes de la defensa, se pierde todo.
- La autorización de "comunidades" en la web es enteramente cosmética en el frontend; la seguridad real depende de un backend propietario de claude.ai que no está en este repo y no se puede auditar ni demostrar con independencia de esa plataforma.
- Coreano tiene ~17-25% del contenido de japonés y cero evaluación propia; chino prácticamente no existe. Esto es coherente con lo que ya sabías, pero ahora está cuantificado.

**Qué lograremos antes de la defensa (si se ejecuta el plan):** una demo que no se cae en vivo, con APK instalable y web desplegada de verdad, evidencia real de calidad (pruebas pasando, no solo código bonito), al menos una validación con usuarios reales, y un discurso honesto y preparado sobre las limitaciones — que es lo que de verdad convence a un jurado de ingeniería, más que ocultar lo que falta.

---

## 2. Qué es, a quién ayuda y diferenciador real

**A quién ayuda:** hispanohablantes que ya intentaron Duolingo/similares para japonés/coreano/chino y se frustraron porque aprenden a decir frases de manual que nadie usa en una conversación real, sin entender por qué se habla así (partículas, formalidad, contexto coloquial).

**Diferenciador real (no de marketing) frente a Duolingo / Mimo / Busuu / LingoDeer:**
- **Contenido explícitamente coloquial** como categoría propia (expresiones, no solo diálogos de cortesía) — Duolingo y Busuu priorizan gramática progresiva genérica reusada entre idiomas; LingoDeer sí es fuerte en gramática asiática pero no en registro coloquial.
- **Ecosistema app + web con la misma fuente de contenido** (JSON versionado, no una base de datos cerrada de una empresa) — portable, auditable, sin vendor lock-in del contenido pedagógico en sí (aunque las comunidades de la web sí dependen de claude.ai, ver §3).
- **Reconocimiento de voz con matching fonético tolerante** (Levenshtein + normalización hiragana/katakana) en vez de solo baterías de opción múltiple.
- **Trazos de kanji con feedback geométrico**, algo que ni Duolingo ni Busuu ofrecen en su versión gratuita.
- Lo que **no** es un diferenciador real todavía: volumen de contenido (muy por debajo de cualquier competidor comercial) y comunidad (sin usuarios reales ni moderación probada).

**Problema concreto que resuelve:** la brecha entre "aprender reglas de gramática" y "entender/producir habla coloquial real" en idiomas de Asia Oriental, con una app que funciona sin conexión (progreso local) y una web complementaria con repaso espaciado y comunidad.

---

## 3. Hallazgos priorizados

| ID | Área | Problema | Severidad | Esfuerzo |
|----|------|----------|-----------|----------|
| H1 | App móvil | `speakeasyMovil/` no tiene git — cero respaldo de versiones | **Alto** | ✅ **Resuelto** (12-04) |
| H2 | App móvil | Nunca se probó en dispositivo/emulador real `[SUPUESTO — no verificable aquí]` | **Crítico** | 2-4h |
| H3 | Web | Bug de datos real: `っ` (sokuon) y `つ` comparten `"romaji":"tsu"` → ambigüedad pedagógica y rompe `practice-quiz.spec.js` en mobile `[VERIFICADO]` | **Alto** | ✅ **Resuelto** (12-04) |
| H4 | App móvil | Release firma con el keystore de **debug** (`android/app/build.gradle.kts`) `[DEDUCIDO]` | **Alto** | ✅ **Resuelto** (12-04) |
| H5 | Web | Autorización de comunidades 100% cosmética en el cliente; reglas reales en backend de claude.ai no auditables desde este repo `[DEDUCIDO]` | **Alto** | 2-4h (mitigación parcial) |
| H6 | App móvil | `test/widget_test.dart` busca texto "¡Hola!" que ya no existe → siempre falla `[VERIFICADO]` | **Alto** | ✅ **Resuelto** (12-04) |
| H7 | Contenido | Coreano: 2-3 lecciones vs 12 de japonés, 0 evaluación propia; chino casi inexistente `[VERIFICADO]` | **Alto** (para la narrativa, no arreglable del todo) | ver §5 |
| H8 | Contenido | ko/zh redactado por IA sin revisión nativa `[SUPUESTO, ya sabido]` | **Alto** | ver §6 |
| H9 | Proceso | Sin validación con usuarios reales todavía | **Alto** | ver §6 |
| H10 | Web | Sin soporte offline (sin service worker/manifest) `[DEDUCIDO]` | Medio | ✅ **Resuelto** (12-04): service worker en `sw.js` |
| H11 | Web | Validación de posts/comentarios solo client-side (`maxlength`) `[DEDUCIDO]` | Medio | ✅ **Resuelto en parte** (12-04): límites reforzados en JS; la autorización real (H5) sigue dependiendo del backend no auditable |
| H12 | Web | Carpetas de datos duplicadas y muertas en `data/` raíz `[VERIFICADO]` | Medio | ✅ **Resuelto** (12-04) |
| H13 | Web | Sin README `[VERIFICADO]` | Medio | ✅ **Resuelto** (12-04) |
| H14 | Web | Nombre de carpeta `webspeakeasy}` con llave literal | Medio | ⚠️ Intentado 3 veces (12-04), bloqueado por el sistema de archivos (probablemente OneDrive sincronizando) — pendiente que lo hagas tú manualmente |
| H15 | App móvil | `applicationId`/paquete siguen en `com.example.speakeasy` `[VERIFICADO]` | Medio | ✅ **Resuelto** (12-04) |
| H16 | App móvil | Mensajes de error de Dart crudos mostrados al usuario si falla un asset `[DEDUCIDO]` | Medio | ✅ **Resuelto** (12-04) |
| H17 | App móvil | Dependencias dev sin usar (`bdd_widget_test`, `build_runner`) `[VERIFICADO]` | Bajo | ✅ **Resuelto** (12-04) |
| H18 | App móvil | Carpeta `assets/content/ho2/` vacía y huérfana `[VERIFICADO]` | Bajo | ✅ **Resuelto** (12-04) |
| H19 | App móvil | 5 avisos de `flutter analyze` (API deprecada de `speech_to_text`, 1 import muerto) `[VERIFICADO]` | Bajo | ✅ **Resuelto en su mayoría** (12-04): de 5 avisos quedó 1, de estilo, sin riesgo |
| H20 | Web | Un solo commit git ("inicial"), sin historial de proceso iterativo `[VERIFICADO]` | Bajo | pasivo (commitear desde ya) |
| H21 | Proceso | Progreso app↔web no sincronizado (ya sabido) | Alto (para "ecosistema") | ver §5 (no realista completo) |
| H22 | Documentación | Informe/UML/Test Plan no localizados, posible desincronización con código | Desconocido | pendiente (tu decisión) |

---

## 4. Plan por fases — calendario de 7 días

Asumo que el día de hoy (2026-12-04) ya está parcialmente consumido por este análisis. Ajusta los días si tu defensa real cae antes/después. Las horas por tarea son estimadas asumiendo que trabajas solo; si dedicas menos de ~3h/día el calendario se corre.

### Vista general por día

| Día | Fecha aprox. | Foco |
|---|---|---|
| 1 | 12-04 (hoy, resto del día) | Aprobar este plan, resolver H1 (git), empezar H3 y H6 |
| 2 | 12-05 | Terminar MÍNIMO INDISPENSABLE de la app (H2, H4, H6, H15, H16) |
| 3 | 12-06 | Terminar MÍNIMO INDISPENSABLE de la web (H3, H5/H11, H10 básico) + deploy real |
| 4 | 12-07 | AVANCE FUERTE: encuesta SUS a 10 personas (lanzarla hoy, no esperar) + limpieza H12-H14, H17-H20 |
| 5 | 12-08 | AVANCE FUERTE: feature de impacto elegida (ver §5) + grabar video de respaldo de la demo |
| 6 | 12-09 | Cerrar AVANCE FUERTE, analizar resultados de la encuesta SUS, actualizar documentación |
| 7 | 12-10 | SI SOBRA TIEMPO + ensayo completo de la demo (2-3 veces) + preparar respuestas a preguntas difíciles |
| Defensa | ~12-11 | — |

### Nivel 1 — MÍNIMO INDISPENSABLE (garantiza una demo estable y sin errores)

| Tarea | Objetivo | Archivos | Criterio de aceptación | Riesgo | Esfuerzo | Depende de |
|---|---|---|---|---|---|---|
| T1.1 | ✅ Dar control de versiones a la app móvil | `speakeasyMovil/` (nuevo `.git`) | `git log` muestra al menos 1 commit; `git status` limpio | Bajo | 0.5h | — |
| T1.2 | ✅ Corregir el bug de datos de romaji duplicado (no solo つ/っ: también afectaba じ/ぢ y ず/づ) | `webspeakeasy}/app.js` (el filtro de opciones del quiz, no los JSON: los datos de つ/っ son correctos, el bug estaba en cómo se armaban las opciones), `tests/helpers.js` y `tests/practice-quiz.spec.js` (el oráculo del test asumía romaji único) | `npx playwright test` da 118/118 en ambos proyectos; verificado en 4 corridas completas + 3 corridas extra del test que antes era intermitente, todas en verde | Bajo | 1-2h | — |
| T1.3 | ✅ Arreglar `widget_test.dart` obsoleto | `speakeasyMovil/test/widget_test.dart` | `flutter test` → 14/14 verde | Bajo | 0.5h | — |
| T1.4 | Probar la app en un dispositivo o emulador Android real | — | Instalación exitosa, recorrido completo de una lección de japonés sin crash, TTS y STT funcionando con permiso de micrófono concedido | **Alto** (depende de tener dispositivo/SDK Android disponible — pregunta abierta en §7) | 2-4h | — |
| T1.5 | ✅ Generar keystore de release propio y compilar APK firmado | `android/app/build.gradle.kts`, nuevo `key.properties` (NO commiteado) | `flutter build apk --release` genera un APK instalable que no usa la firma de debug — verificado con `apksigner verify --print-certs` | Medio | 1-2h | — (no dependió de T1.4: se verificó por build + inspección del APK, sin dispositivo) |
| T1.6 | ✅ Reemplazar `applicationId`/paquete `com.example.speakeasy` | `android/app/build.gradle.kts`, `MainActivity.kt` | App compila con el nuevo id — verificado con `aapt dump badging` sobre el APK real | Bajo | 1h | — |
| T1.7 | ✅ Mensajes de error amigables al fallar un asset | `lesson_content_page.dart`, `kana_page.dart`, `stories_page.dart`, `theory_page.dart`, `theory_topic_page.dart`, nuevo `content_error_view.dart` | Tests nuevos confirman que no se filtra texto como "FormatException" a la pantalla | Bajo | 2-3h | — |
| T1.8 | ✅ Endurecer client-side las reglas de comunidades | `webspeakeasy}/app.js` (límites de longitud recortados en JS antes de cada escritura, no solo vía `maxlength`) | `npx playwright test` 118/118 tras el cambio; límites ya no dependen solo de un atributo HTML editable desde el inspector | Medio | 2-3h | — |
| T1.9 | Desplegar la web de verdad (no solo como artefacto de claude.ai) y conseguir un APK descargable | `webspeakeasy}/` (sin tocar código, solo deploy) | URL pública accesible sin cuenta de claude.ai, cayendo a "modo local" correctamente; APK disponible para instalar en el dispositivo del jurado si quieren probarlo | Medio | 2-3h | T1.5 |
| T1.10 | Preparar plan B de demo (video grabado + capturas) por si falla wifi/dispositivo en vivo | — | Video de 3-5 min cubriendo el flujo completo de ambas plataformas, guardado localmente y en la nube | Bajo | 2h | T1.4, T1.9 |

### Nivel 2 — AVANCE FUERTE (lo que impresiona al jurado)

| Tarea | Objetivo | Archivos | Criterio de aceptación | Riesgo | Esfuerzo | Depende de |
|---|---|---|---|---|---|---|
| T2.1 | Encuesta SUS con ~10 personas reales | — (instrumento externo, p.ej. Google Forms) | 10 respuestas completas, puntaje SUS calculado (ver §6) | Medio (depende de reclutar gente a tiempo — lánzala **hoy**) | 3h armar + días de espera en paralelo | — |
| T2.2 | Limpieza de repo (H12, H13, H14, H17, H18, H19, H20) | carpetas duplicadas de `data/`, README nuevo en web, rename de carpeta, `pubspec.yaml`, carpeta vacía, API deprecada de `speech_to_text` | `grep`/`find` no encuentra referencias rotas tras el rename; `flutter analyze` sin avisos | Bajo | 3-4h total | T1.1 (para la web ya hay git) |
| T2.3 | ✅ (12-04) Repaso espaciado (SRS) en la app móvil, portado de la web | `speakeasyMovil/lib/data/progress_store.dart`, `lib/features/review/*.dart` (nuevo), `test/review_srs_test.dart` (nuevo) | `flutter test` 26/26, `flutter analyze` sin avisos nuevos; algoritmo verificado contra el de `app.js` (mismas cajas/intervalos); alcance limitado a kana/hangul, documentado | Medio-Alto | 1-2 días | T1.1-T1.9 completos |
| T2.4 | Revisión dirigida de contenido ko/zh por una fuente confiable (no tiene que ser nativo formal: puede ser un hablante conocido, un profesor, o fuentes de referencia cruzadas como diccionarios/gramáticas reconocidas) | `assets/content/ko/`, `assets/content/zh/`, equivalentes en web | Al menos las lecciones y el abecedario de coreano revisados y con correcciones documentadas (aunque sea informalmente) | Medio | 2-4h si consigues a alguien | — |
| T2.5 | ✅ (12-04) README nuevo para la web y la app | `speakeasyMovil/README.md` (✅ hecho, 12-04: refleja japonés+coreano, pasos de build/run reales, firma de release, limitaciones), `webspeakeasy}/README.md` (✅ hecho) | README refleja el estado real multi-idioma y los pasos de build/run verificados en T1.4/T1.9 | Bajo | 1-2h | T1.4-T1.9 |

### Nivel 3 — SI SOBRA TIEMPO

| Tarea | Objetivo | Riesgo | Esfuerzo |
|---|---|---|---|
| T3.1 | Modularizar `app.js` en módulos ES (sin bundler) | Bajo, pero puede introducir regresiones de última hora | 1 día |
| T3.2 | Exportar/importar progreso entre app y web por código/archivo (sustituto ligero de sync real) | Medio | 4-6h |
| T3.3 | ✅ (12-04) Service worker básico para offline en la web | Bajo-Medio | 3-5h |
| T3.4 | Agregar 2-3 lecciones más a coreano o chino | Bajo | 2-3h por lección |
| T3.5 | Renombrar el campo `"romaji"` a algo neutral (`"translit"`) en los JSON de chino | Bajo | 1h (toca varios archivos) |
| T3.6 | Panel simple de métricas (conteo de posts/miembros/XP agregado) en la web | Bajo | 3-4h |

---

## 5. Propuestas de funcionalidad de alto impacto

| Propuesta | Realista en 1 semana | Por qué |
|---|---|---|
| **Backend compartido tipo Supabase para sincronizar app↔web** | **No** (como sync completo y robusto) | Requiere diseño de esquema, autenticación, migración de datos locales existentes, y probarlo en ambos lados bajo presión de tiempo. Es exactamente el tipo de feature que falla en vivo si se apura. Alternativa real: T3.2 (exportar/importar por código), o dejarlo como "trabajo futuro" bien documentado y justificado — un jurado valora más un roadmap honesto que un backend a medio probar. |
| **Chino completo en la app móvil** | **No** | No hay contenido, no hay pantallas específicas probadas, y el tiempo se necesita para estabilizar lo que ya existe. Mantenerlo como "Próximamente" es la decisión correcta ya tomada. |
| **Repaso espaciado (SRS) también en la app móvil** | **Sí — ✅ hecho (12-04, T2.3)** | La web ya tenía un Leitner funcional y probado (`app.js`); se portó la lógica (no la UI, que es nativa de Flutter) a Dart reutilizando `progress_store.dart`. Acotado a kana/hangul (ver nota en §4, T2.3). |
| **Modo offline en la web (service worker)** | **Sí** | Bajo riesgo, varias horas, y es un seguro de vida para la demo si el wifi del lugar de defensa falla. No se eligió como T2.3 (se priorizó SRS); sigue disponible como candidato para el Nivel 3 (T3.3) si sobra tiempo. |
| **Evaluación de pronunciación más allá del matching exacto** | **Parcial** | Ya existe Levenshtein + normalización; mejorar el feedback (mostrar qué sílaba falló) es pulido, no un feature nuevo. Bajo riesgo, pero bajo impacto frente al jurado comparado con SRS u offline. |
| **Encuesta SUS con usuarios reales** | **Sí, y debería ser prioridad** | Es la evidencia más barata y más convincente que puedes mostrar. Lánzala el día 1-2 para que las respuestas lleguen mientras trabajas en el resto. |
| **Panel de métricas/analítica** | **Sí, versión simple** | Los datos de comunidades ya existen; agregar una vista de conteos es horas, no días. |
| **Mejoras de accesibilidad** | **Sí, incremental** | La base ya es razonable (aria, roles, responsive real). Mejoras puntuales son bajo riesgo. |

**T2.3 resuelto (12-04):** elegiste SRS en la app móvil, ya implementado (ver §4 y progreso de arriba). Offline en la web queda disponible en el Nivel 3 (T3.3) si sobra tiempo.

---

## 6. Plan de calidad y evidencia

**Pruebas automáticas a añadir:**
- Un test Playwright que cubra específicamente el caso つ/っ corregido (regresión).
- Tests Flutter que reemplacen `widget_test.dart` por algo que sí verifique la pantalla de bienvenida real.
- Si se implementa SRS en Flutter (T2.3): tests unitarios de las transiciones de caja, igual que ya existen en la web.

**CI:** el `Jenkinsfile` de la web existe pero no está integrado con la app móvil. No es realista montar CI nuevo en una semana con valor; mejor dejarlo documentado como trabajo futuro y enfocar el tiempo en T1/T2.

**Validación con usuarios (encuesta SUS):**
1. Reclutar ~10 personas (compañeros, familia, conocidos que no sean el jurado) — día 1-2.
2. Darles una tarea guiada de 10-15 min: elegir idioma, completar una lección, usar el abecedario, opcionalmente usar la web.
3. Aplicar el cuestionario SUS estándar (10 preguntas, escala Likert 1-5).
4. Calcular el puntaje SUS: por cada pregunta impar, puntaje = respuesta − 1; por cada par, puntaje = 5 − respuesta; sumar los 10, multiplicar por 2.5. Resultado 0-100; >68 se considera sobre el promedio.
5. Reportar al jurado: puntaje numérico + 2-3 citas textuales de feedback (positivo y negativo, sin maquillar).

**Revisión de contenido:** no es realista una revisión lingüística formal y completa de ko/zh en una semana. Prioriza T2.4 (revisión dirigida, aunque informal) sobre las lecciones de coreano, que es lo que más se muestra en demo si decides mostrar algo más que japonés.

**Evidencia para la defensa:** capturas de pantalla de `flutter test` y `npx playwright test` en verde, el puntaje SUS, el video de respaldo (T1.10), y el APK/URL reales.

---

## 7. Plan de documentación y defensa

**Qué actualizar en informe/UML/Test Plan:** no puedo decirte qué está desactualizado porque no tengo esos archivos (ver nota inicial). En cuanto los compartas, lo comparo contra este reporte. Mientras tanto, lo que SÍ sabemos que cambió desde cualquier versión anterior de la documentación: soporte multi-idioma (ja/ko/zh), la existencia de la web como segunda plataforma, y las comunidades.

**Estructura sugerida de la presentación:**
1. Problema y propuesta de valor (§2) — sin exagerar el alcance.
2. Demo en vivo (app + web), con plan B listo si falla algo.
3. Arquitectura técnica (capas en Flutter, estructura declarativa en la web).
4. Evidencia de calidad: pruebas pasando, SUS, hallazgos corregidos esta semana (mostrar que sabes auditar tu propio trabajo es un punto a favor, no en contra).
5. Limitaciones honestas y roadmap (coreano/chino, sync app↔web, revisión nativa de contenido).
6. Cierre: viabilidad (ver pregunta de costos en §8) e impacto social.

**Guion de demo con plan B:**
- Orden sugerido: bienvenida → selección de idioma → lección de japonés con TTS/STT → abecedario → (si hay tiempo) web: comunidad y SRS.
- Plan B si falla el wifi: mostrar el modo local de la web (ya degrada correctamente) y narrar que así funciona siempre offline en progreso/estudio, solo las comunidades necesitan red.
- Plan B si falla el dispositivo Android: el video grabado (T1.10) + la web en una laptop.

**Preguntas difíciles probables y respuestas honestas sugeridas:**
- *"¿Por qué coreano y chino tienen tan poco contenido?"* → "Priorizamos profundizar japonés primero para validar el enfoque pedagógico completo (coloquial + trazos + evaluación) antes de replicarlo; coreano ya tiene la arquitectura lista para escalar, chino está planeado explícitamente como 'próximamente' y no lo ocultamos."
- *"¿Cómo garantizan que el contenido en coreano/chino es correcto si lo generó una IA?"* → "Es una limitación real que admitimos. Hicimos una revisión dirigida de [lo que se revisó en T2.4] pero no es una validación lingüística formal; es el siguiente paso antes de cualquier lanzamiento público."
- *"¿Qué pasa si alguien manipula la base de comunidades desde la consola del navegador?"* → "La autorización de escritura real la impone el backend de la plataforma donde corre hoy (claude.ai); el frontend solo refleja esos permisos. Es una limitación de esta fase: para un despliegue independiente necesitaríamos mover esas reglas a un backend propio con RLS, que es justamente la funcionalidad de sincronización que dejamos como trabajo futuro."
- *"¿Está esto probado en un dispositivo real / con usuarios reales?"* → responde con los resultados concretos de T1.4 y T2.1, sean los que sean.
- *"¿Qué pasa si el progreso en la app y en la web no coinciden?"* → "Hoy son independientes a propósito; no hay sincronización automática. [Si se hizo T3.2: pueden transferirse manualmente por código.]"

---

## 8. Riesgos y decisiones que dependen de ti

1. **¿Tienes un dispositivo Android físico o un emulador funcional disponible para T1.4?** Sin esto, no podemos cerrar el hallazgo más crítico (H2) ni generar el APK de demo con confianza.
2. **¿Cuántas horas por día puedes dedicar realmente de aquí a la defensa?** El calendario de §4 asume ~3-4h/día; si es menos, hay que recortar el Nivel 2 y 3.
3. **¿Confirmas la fecha exacta de la defensa?** Usé ~2026-12-11 como estimado de "una semana"; si es otra fecha, ajusto el calendario.
4. ~~Para T2.3 (SRS en Flutter vs. offline en la web): ¿cuál prefieres priorizar?~~ **Respondida (12-04): SRS en Flutter, ya implementado.**
5. **¿Tienes acceso a 10 personas dispuestas a hacer la encuesta SUS en los próximos 2-3 días?** Si no, hay que reclutar hoy mismo o bajar la expectativa a menos personas.
6. **¿Tienes a alguien (nativo o con buen nivel) que pueda revisar aunque sea las lecciones de coreano en T2.4?**
7. **¿Dónde están el informe, el UML y el Test Plan?** Si me los compartes, completo la comparación del Paso 2 que quedó pendiente.
8. **Confirmación sobre Supabase:** entiendo que lo habías pensado para sincronizar app↔web. Mi recomendación es **no** intentarlo completo esta semana (ver §5) — ¿estás de acuerdo, o prefieres que exploremos una versión mínima de todos modos?

---

*Fin de la Fase 1. No se ha tocado ningún archivo del proyecto. Esperando tu aprobación o ajustes antes de modificar cualquier código.*
