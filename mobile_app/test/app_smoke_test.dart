import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vidaverde/app.dart';
import 'package:vidaverde/data/mock_sensor_repository.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  testWidgets('la app renderiza y navega en una pantalla de teléfono',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = MockSensorRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(VidaVerdeApp(repository: repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Inicio
    expect(find.text('CALIDAD DEL AGUA'), findsOneWidget);
    expect(find.text('Sensores en vivo'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('RECOMENDACIÓN DE CUIDADO'), findsOneWidget);

    // Sensores
    await tester.tap(find.text('Sensores'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Todo lo que mide'), findsOneWidget);

    // Detalle de pH desde la lista
    await tester.tap(find.text('pH del agua').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('TENDENCIA'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cuidado del sensor'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Historial
    await tester.tap(find.text('Historial'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tu sistema en el tiempo'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Eventos recientes'), findsOneWidget);

    // Ajustes
    await tester.tap(find.text('Ajustes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Firebase Realtime Database'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('RANGOS IDEALES CONFIGURADOS'), findsOneWidget);

    // Centro de alertas desde Inicio
    await tester.tap(find.text('Inicio'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.drag(find.byType(ListView).first, const Offset(0, 700));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.notifications_none_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Centro de alertas'), findsOneWidget);

    // Desmontar la app para cancelar el temporizador del modo demo.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
