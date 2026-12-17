class AppConfig {
  AppConfig._();

  /// Activa Firebase con:
  /// flutter run --dart-define=USE_FIREBASE=true
  static const bool useFirebase = bool.fromEnvironment(
    'USE_FIREBASE',
    defaultValue: false,
  );

  /// Nodo raíz en Firebase Realtime Database.
  static const String databaseRoot = 'vidaverde';

  static const String deviceName = 'VidaVerde Hub';
}
