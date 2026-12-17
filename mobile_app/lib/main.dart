import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/app_config.dart';
import 'data/firebase_sensor_repository.dart';
import 'data/mock_sensor_repository.dart';
import 'data/sensor_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');

  SensorRepository repository;
  String? startupNotice;

  if (AppConfig.useFirebase) {
    try {
      // En Android/iOS toma la configuración de google-services.json y
      // GoogleService-Info.plist. En web, pasa
      // `options: DefaultFirebaseOptions.currentPlatform` desde
      // `firebase_options.dart` (lo genera `flutterfire configure`).
      await Firebase.initializeApp();
      repository = FirebaseSensorRepository();
    } catch (error) {
      debugPrint('No se pudo inicializar Firebase: $error');
      startupNotice =
          'Firebase no está configurado. Se muestran datos de demostración.';
      repository = MockSensorRepository();
    }
  } else {
    repository = MockSensorRepository();
  }

  runApp(
    VidaVerdeApp(
      repository: repository,
      startupNotice: startupNotice,
    ),
  );
}
