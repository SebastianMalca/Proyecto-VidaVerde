# Proyecto VidaVerde

Sistema acuapónico con monitoreo de sensores en tiempo real. Este repositorio
reúne el diseño de la app móvil, una **maqueta web navegable** para revisar el
diseño sin compilar y el **código fuente Flutter** listo para conectar a
Firebase.

```
Proyecto VidaVerde/
├── Sensores.xlsx          # Ficha de los sensores y su ubicación
├── design-preview/        # Maqueta web interactiva (HTML/CSS/JS)
├── mobile_app/            # App Flutter (lib/ + pubspec.yaml + README)
├── firebase/              # Reglas y datos de ejemplo para Realtime Database
└── README.md
```

## ¿Flutter o Java? — Recomendación

**Usa Flutter.** Para un proyecto acuapónico como VidaVerde, Flutter gana en
casi todos los criterios prácticos frente a Java/Kotlin nativo (o frente a una
app web con Java/Spring):

| Criterio | Flutter | Java / Kotlin nativo |
| --- | --- | --- |
| Plataformas | Android, iOS, web y escritorio con un solo código | Android con Kotlin/Java; iOS exige Swift aparte |
| Tiempo de desarrollo | Muy rápido: hot reload y widgets listos | Más lento: XML/Compose por plataforma |
| Diseño | Se controla píxel a píxel; el mismo diseño en todos lados | Depende de cada plataforma |
| Firebase | SDK oficial (`firebase_core`, `firebase_database`) | SDK oficial, pero solo en su plataforma |
| Curva de aprendizaje | Dart es sencillo si ya sabes Java/C# | Java es más verboso; Kotlin es moderno |
| Para el colegio / feria de ciencias | Un solo proyecto para mostrar en cualquier teléfono | Necesitas un proyecto Android (y otro iOS) |
| IoT / ESP32 | La app solo lee Firebase; el firmware va aparte | Igual |
| Cuándo elegirlo | Es la opción recomendada aquí | Solo si ya tienes experiencia en Android nativo y no te interesa iOS |

Java **no es una mala opción** si el requisito fuera exclusivamente Android y
ya existiera un equipo con experiencia nativa. Pero para VidaVerde conviene
invertir ese tiempo en los sensores y en Firebase, no en duplicar pantallas.

## Sensores del sistema

| Sensor | Qué mide | Unidad | Rango ideal | Ubicación |
| --- | --- | --- | --- | --- |
| PH-4502C | Alcalinidad / pH del agua | pH | 6,5 – 7,5 | Sumergido, con la tapa transparente retirada |
| DHT11 | Temperatura ambiente | °C | 22 – 28 | Pecera o cámara de cultivo, **no sumergible** |
| DHT11 | Humedad relativa | % | 50 – 70 | Igual que la temperatura |
| TDS Meter | Sólidos disueltos totales | ppm | 300 – 600 | Criadero de peces, solo la punta |
| HC-SR04 | Distancia ultrasónica al agua | cm | 10 – 30 | Parte alta del tanque, apuntando al agua |

Notas clave que la app muestra al usuario:

- El **pH** se mide con la sonda sumergida y sin la tapa azul; calibración con
  buffer 4.0 y 7.0 cada 2–3 semanas.
- El **DHT11** nunca se sumerge ni se rocía.
- El **TDS** sí es sumergible, pero los cables no.
- El **HC-SR04** va fijo arriba del tanque. En un tanque de 40 cm, menos de 6 cm
  al agua significa **riesgo de rebalse**.

## Vista previa del diseño (sin instalar nada)

Abre `design-preview/index.html` en Chrome, Edge o Firefox. Es una maqueta
autocontenida, en español, con datos que cambian cada 5 segundos.

Pantallas de acceso directo:

| Vista | URL |
| --- | --- |
| Inicio | `design-preview/index.html` |
| Sensores | `design-preview/index.html?view=sensors` |
| Historial | `design-preview/index.html?view=history` |
| Ajustes | `design-preview/index.html?view=settings` |
| Detalle de pH | `design-preview/index.html?sensor=ph` |
| Alertas | `design-preview/index.html?alerts=1` |

También hay capturas listas en `design-preview/`:

- `preview-home.png`
- `preview-sensors.png`
- `preview-history.png`
- `preview-settings.png`
- `preview-detail.png`
- `preview-alerts.png`

La maqueta sirve como referencia visual: el código Flutter reproduce las mismas
pantallas y componentes.

## Capturas de la app Flutter

Capturas reales del código Flutter (build web, viewport de 390 × 844):

| Inicio | Sensores | Historial |
| :---: | :---: | :---: |
| ![Inicio](mobile_app/screenshots/flutter-home.png) | ![Sensores](mobile_app/screenshots/flutter-sensors.png) | ![Historial](mobile_app/screenshots/flutter-history.png) |
| **Detalle de sensor** | **Ajustes** | **Centro de alertas** |
| ![Detalle](mobile_app/screenshots/flutter-detail.png) | ![Ajustes](mobile_app/screenshots/flutter-settings.png) | ![Alertas](mobile_app/screenshots/flutter-alerts.png) |

## App Flutter

```powershell
cd mobile_app
flutter pub get
flutter run                 # Android, iOS o escritorio
flutter run -d chrome       # vista rápida en el navegador
```

Sin configuración, la app arranca con **datos simulados** (`MockSensorRepository`).
Para leer datos reales:

1. Crea el proyecto en Firebase y habilita **Realtime Database**.
2. Ejecuta `flutterfire configure` dentro de `mobile_app/`.
3. Publica las reglas de `firebase/database.rules.json`.
4. Importa `firebase/sample-data.json` para probar.
5. Corre `flutter run --dart-define=USE_FIREBASE=true`.

El detalle completo (estructura JSON, ESP32, solución de problemas) está en
[`mobile_app/README.md`](mobile_app/README.md).

## Flujo de datos

```
Sensores (pH, DHT11, TDS, HC-SR04)
        │  ESP32
        ▼
Firebase Realtime Database
   vidaverde/
     device/   { name, online, lastSeen }
     sensors/  { ph, temperature, humidity, tds, waterDistance }
        │  firebase_database (stream en vivo)
        ▼
App Flutter  →  Inicio · Sensores · Historial · Alertas · Ajustes
```

## Estado del proyecto

- [x] Lectura y normalización de los datos de `Sensores.xlsx`.
- [x] Maqueta web interactiva con las 6 pantallas y design system.
- [x] Modelo de sensores, umbrales y formato en español.
- [x] Repositorios demo y Firebase, estado global y navegación.
- [x] Pantallas Flutter: inicio, sensores, historial, ajustes, detalle y alertas.
- [x] Reglas y datos de ejemplo de Realtime Database.
- [x] Carpetas `android/`, `ios/` y `web/` generadas con Flutter 3.44.
- [x] `flutter analyze` sin advertencias y 5 pruebas aprobadas.
- [x] Capturas reales de la app Flutter en `mobile_app/screenshots/`.
- [ ] Registrar el proyecto en Firebase y compilar el APK.
- [ ] Firmware del ESP32 que publique las lecturas cada 5 segundos.
