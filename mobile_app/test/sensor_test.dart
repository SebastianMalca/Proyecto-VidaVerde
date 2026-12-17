import 'package:flutter_test/flutter_test.dart';
import 'package:vidaverde/models/sensor.dart';

void main() {
  group('Clasificación por umbrales', () {
    test('pH distingue óptimo, atención, crítico y sin señal', () {
      expect(SensorKind.ph.statusFor(7.0), SensorStatus.optimal);
      expect(SensorKind.ph.statusFor(7.9), SensorStatus.warning);
      expect(SensorKind.ph.statusFor(8.4), SensorStatus.critical);
      expect(
        SensorKind.ph.statusFor(7.0, online: false),
        SensorStatus.offline,
      );
    });

    test('el nivel de agua marca crítico por debajo de 6 cm', () {
      expect(SensorKind.waterDistance.statusFor(18.0), SensorStatus.optimal);
      expect(SensorKind.waterDistance.statusFor(5.0), SensorStatus.critical);
    });
  });

  group('Formato de valores', () {
    test('usa coma decimal y los decimales de cada sensor', () {
      expect(SensorKind.ph.format(7.0), '7,00');
      expect(SensorKind.temperature.format(24.64), '24,6');
      expect(SensorKind.humidity.format(63.4), '63');
      expect(SensorKind.tds.format(486.2), '486');
      expect(SensorKind.waterDistance.format(18.42), '18,4');
    });

    test('etiqueta del rango ideal', () {
      expect(SensorKind.ph.idealLabel, '6,5 – 7,5 pH');
      expect(SensorKind.temperature.idealLabel, '22,0 – 28,0 °C');
    });
  });
}
