# Speakeasy (móvil)

App Flutter para aprender japonés y coreano como se hablan de verdad, pensada para
hispanohablantes. Companion de [Speakeasy Web](../webspeakeasy): misma ruta de estudio
(abecedarios, lecciones, teoría, evaluación) más repaso espaciado (SRS tipo Leitner),
reconocimiento de voz y práctica de trazos a mano.

## Cómo correrla

1. Entra a la carpeta `speakeasyMovil`.
2. Ejecuta `flutter pub get`.
3. Conecta un teléfono/emulador Android y ejecuta `flutter run`.

Los archivos de `assets/content/` son JSON de contenido. Si cambias alguno, reinicia la app
(hot reload no los vuelve a leer: `ContentRepository` los cachea en memoria).

### Compilar un APK firmado

El build de release firma con `android/key.properties` + `android/speakeasy-release.keystore`
si existen (ninguno de los dos está en git: ver `android/.gitignore`). Sin esos archivos,
`flutter build apk --release` cae automáticamente a la firma de debug, así que compila igual,
solo que sin una firma propia para publicar.

## Pruebas

```
flutter analyze
flutter test
```

Las pruebas son de lógica pura (SRS, idiomas, coincidencia de trazos) y de widgets puntuales;
no hay pruebas end-to-end con un emulador real todavía.

## Estructura

```
lib/
  core/            Idioma activo, tema, voz (TTS + reconocimiento de voz), widgets compartidos
  data/            Modelos de contenido, ContentRepository (lee los JSON), ProgressStore
  features/
    home/          Pantalla de inicio
    kana/          Abecedarios (hiragana/katakana/hangul) y sus unidades
    lessons/       Lecciones estructuradas, historias, expresiones coloquiales
    theory/        Teoría gramatical
    quiz/          Evaluación por etapa (desbloquea la siguiente)
    review/        Repaso espaciado (SRS), tarjetas que se voltean
    writing/       Práctica de trazos a mano (hiragana/katakana/kanji)
    shell/         Navegación inferior entre las pestañas de arriba
assets/content/<ja|ko>/   Contenido por idioma: kana, lecciones, teoría, expresiones
```

## Limitaciones conocidas

- El repaso espaciado (pestaña "Repasar") solo cubre caracteres de kana/hangul. El
  vocabulario de las lecciones usa dos modelos de contenido distintos (lecciones
  estructuradas y expresiones coloquiales); juntarlo en el mismo repaso queda para una
  siguiente iteración.
- No hay sincronización en la nube: el progreso vive en `SharedPreferences`, por idioma,
  solo en el teléfono. Desinstalar la app borra el avance.
- El contenido de coreano es más reducido que el de japonés y no ha sido revisado por
  hablantes nativos.
- No se ha probado todavía en un dispositivo Android físico ni en un emulador dentro de
  este entorno de desarrollo (sin acceso a uno); solo se verificó que compila, analiza y
  pasa sus pruebas.
