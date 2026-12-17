import '../models/sensor.dart';

/// Fuente de datos del sistema. Permite alternar entre Firebase y el modo
/// demostración sin cambiar la interfaz.
abstract class SensorRepository {
  Stream<SystemSnapshot> watchSystem();

  Future<void> refresh();

  void dispose();
}
