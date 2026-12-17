# VidaVerde · App móvil (Flutter)

Aplicación móvil del sistema acuapónico **VidaVerde**. Lee las mediciones de los
sensores del archivo `Sensores.xlsx` y las muestra en español, con umbrales
ideales, historial y alertas.

| Sensor | Métrica | Unidad | Rango ideal |
| --- | --- | --- | --- |
| PH-4502C | Alcalinidad / pH | pH | 6,5 – 7,5 |
| DHT11 | Temperatura ambiente | °C | 22 – 28 |
| DHT11 | Humedad relativa | % | 50 – 70 |
| TDS Meter | Sólidos disueltos totales | ppm | 300 – 600 |
| HC-SR04 | Distancia al agua (nivel) | cm | 10 – 30 |

El HC-SR04 se monta en la parte alta de un tanque de 40 cm: menos de 6 cm de
distancia al agua significa **riesgo de rebalse**.

## Pantallas incluidas

- **Inicio**: puntaje de calidad del agua, estado del dispositivo y tarjetas de
  los 4 dispositivos (el DHT11 muestra temperatura y humedad juntas).
- **Sensores**: listado de las 5 lecturas con filtros por Agua / Aire / Nivel.
- **Historial**: gráfico de línea por sensor con periodos de 24 h, 7 y 30 días,
  mínimo / promedio / máximo y eventos recientes.
- **Ajustes**: estado del dispositivo, conexión a Firebase, interruptores de
  notificaciones y tabla de rangos ideales.
- **Detalle de sensor**: lectura grande, tendencia, barra de rango, ubicación
  recomendada y buenas prácticas.
- **Centro de alertas**: alertas activas y resueltas, filtro de no leídas.

La app funciona sin configurar nada con `MockSensorRepository` (datos simulados
que cambian cada 5 segundos). Para usar datos reales se activa Firebase.

## Requisitos

- Flutter 3.19 o superior (Dart 3.3+). Verifica con `flutter --version`.
- Un proyecto de Firebase con **Realtime Database** habilitada.

## 1. Abrir la app en modo demostración

El proyecto ya incluye las carpetas `android/`, `ios/` y `web/`. Desde la
carpeta `mobile_app`:

```powershell
flutter pub get
flutter run                 # Android (emulador o teléfono) o escritorio
flutter run -d chrome       # vista rápida en el navegador
```

Sin `--dart-define` la app arranca en modo demo (`USE_FIREBASE=false`) con
lecturas simuladas.

Si necesitas regenerar las carpetas de plataforma:

```powershell
flutter create . --platforms=android,ios,web --org com.vidaverde --project-name vidaverde
```

## 2. Conectar Firebase

### 2.1 Crear el proyecto

1. Entra a <https://console.firebase.google.com/> y crea el proyecto
   `vidaverde`.
2. En **Compilación → Realtime Database**, crea la base de datos (región más
   cercana, por ejemplo `us-central1`).
3. Copia la URL de la base: `https://vidaverde-default-rtdb.firebaseio.com`.

### 2.2 Registrar las apps

Con la CLI de FlutterFire:

```powershell
dart pub global activate flutterfire_cli
cd mobile_app
flutterfire configure --project=vidaverde
```

Esto genera `lib/firebase_options.dart` y descarga
`android/app/google-services.json` e `ios/Runner/GoogleService-Info.plist`.
Selecciona al menos Android e iOS.

> `firebase_options.dart` está en `.gitignore` porque contiene configuración del
> proyecto. Cada desarrollador debe generarlo con `flutterfire configure`.

### 2.3 Reglas de la base de datos

Copia el contenido de [`../firebase/database.rules.json`](../firebase/database.rules.json)
en **Realtime Database → Reglas** y publica.

Las reglas permiten lectura pública (la app móvil) y escritura solo a usuarios
autenticados (el dispositivo). Para una prueba rápida sin autenticación en el
ESP32 puedes usar `".write": true` **solo en desarrollo**.

### 2.4 Datos de ejemplo

En **Realtime Database → Datos → Importar JSON**, usa
[`../firebase/sample-data.json`](../firebase/sample-data.json). La estructura
que lee la app es:

```json
{
  "vidaverde": {
    "device": {
      "name": "VidaVerde Hub",
      "online": true,
      "lastSeen": 1765600000000
    },
    "sensors": {
      "ph":            { "value": 7.12, "updatedAt": 1765600000000, "online": true },
      "temperature":   { "value": 24.6, "updatedAt": 1765600000000, "online": true },
      "humidity":      { "value": 63,   "updatedAt": 1765600000000, "online": true },
      "tds":           { "value": 486,  "updatedAt": 1765600000000, "online": true },
      "waterDistance": { "value": 18.4, "updatedAt": 1765600000000, "online": true }
    }
  }
}
```

Notas del formato:

- `updatedAt` y `lastSeen` son **milisegundos** (`millis()` del ESP32).
- Cada sensor también acepta un número directo (`"ph": 7.12`) o el formato
  corto `{ "value": 7.12 }`.
- El repositorio reconoce alias: `temperature`/`temp`, `humidity`/`hum`,
  `waterDistance`/`waterLevel`/`distance`/`level`.
- Si `device.lastSeen` tiene más de 5 minutos de antigüedad, la app marca el
  dispositivo como *sin señal*.

### 2.5 Ejecutar contra Firebase

```powershell
flutter run --dart-define=USE_FIREBASE=true
```

Si Firebase no se inicializa (falta `firebase_options.dart` o las apps no están
registradas), la app no se cierra: muestra un aviso y vuelve al modo demo.

> En **web** Firebase necesita las opciones explícitas: importa
> `firebase_options.dart` y usa
> `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
> En Android e iOS basta con los archivos nativos.

## 3. Envío de datos desde el ESP32

Ejemplo con ESP32 + Firebase Client (Arduino):

```cpp
FirebaseJson sensors;
sensors.set("ph/value", phValue);
sensors.set("ph/updatedAt", millisTimestamp);
sensors.set("temperature/value", temperature);
sensors.set("temperature/updatedAt", millisTimestamp);
sensors.set("humidity/value", humidity);
sensors.set("humidity/updatedAt", millisTimestamp);
sensors.set("tds/value", tdsValue);
sensors.set("tds/updatedAt", millisTimestamp);
sensors.set("waterDistance/value", distanceCm);
sensors.set("waterDistance/updatedAt", millisTimestamp);

Firebase.RTDB.updateNode(&fbdo, "/vidaverde/sensors", &sensors);

FirebaseJson device;
device.set("name", "VidaVerde Hub");
device.set("online", true);
device.set("lastSeen", millisTimestamp);
Firebase.RTDB.updateNode(&fbdo, "/vidaverde/device", &device);
```

El `millisTimestamp` debe ser la hora real en milisegundos (sincroniza el ESP32
por NTP), no el uptime.

## 4. Arquitectura del código

Además de `lib/`, el proyecto incluye `android/`, `ios/` y `web/` (generados con
Flutter 3.44), `test/` con pruebas de umbrales y de navegación, y
`screenshots/` con capturas reales de la app en un teléfono de 390 × 844.

```
lib/
├── main.dart                  # Arranque, modo demo vs Firebase
├── app.dart                   # MaterialApp + AppScope
├── core/
│   ├── app_config.dart        # USE_FIREBASE, nodo raíz
│   ├── chart_period.dart      # 24 h / 7 d / 30 d
│   ├── formatters.dart        # fechas, "hace 3 min", filtros de historial
│   └── theme.dart             # colores, tema Material 3, iconos por sensor
├── data/
│   ├── sensor_repository.dart       # interfaz
│   ├── mock_sensor_repository.dart  # datos simulados
│   └── firebase_sensor_repository.dart
├── models/sensor.dart         # SensorKind, umbrales, lecturas, alertas
├── state/
│   ├── app_state.dart         # ChangeNotifier con snapshot y alertas
│   └── app_scope.dart         # InheritedNotifier
├── screens/                   # inicio, sensores, historial, ajustes, detalle, alertas
└── widgets/                   # tarjetas, gráficos, barras, navegación
```

Los umbrales viven en un solo lugar: `SensorKind` (`idealMin`, `idealMax`,
`warnMin`, `warnMax`). Cambiarlos ahí actualiza las tarjetas, el historial, las
alertas y la barra de rango.

## 5. Comandos útiles

```powershell
flutter pub get
flutter analyze
flutter test
flutter run                 # modo demo
flutter run -d chrome       # vista rápida en navegador
flutter build apk --release
flutter build web --release
```

## 6. Problemas frecuentes

| Síntoma | Causa / solución |
| --- | --- |
| `No se pudo inicializar Firebase` | Falta `flutterfire configure` o los archivos nativos. La app sigue en modo demo. |
| Permiso denegado en Realtime Database | Revisa las reglas; el nodo debe ser `vidaverde`. |
| Todo aparece "sin señal" | `device.lastSeen` está viejo o en segundos en vez de milisegundos. |
| Los gráficos salen casi vacíos | En Firebase solo se acumula el historial de la sesión; el histórico largo requiere guardar series en otro nodo. |
| Error de versión de `intl` | Ajusta el rango de `intl` en `pubspec.yaml` a la versión que pida tu SDK. |

## 7. Vista previa sin compilar

En la raíz del proyecto está la maqueta web navegable
[`../design-preview/index.html`](../design-preview/index.html). Reproduce la
misma interfaz con datos simulados y sirve como referencia visual sin necesidad
de Flutter.
