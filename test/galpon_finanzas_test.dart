import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets('lotes y finanzas comparten solo los galpones 1 y 2', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState.instance..ensureSeeded();
    expect(state.galpones, ['Galpón 1', 'Galpón 2']);
    expect(state.lotes.map((lote) => lote.galpon).toSet(), {
      'Galpón 1',
      'Galpón 2',
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.lotes);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar nuevo galpón'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    expect(find.text('Galpón 1'), findsWidgets);
    expect(find.text('Galpón 2'), findsWidgets);
    expect(find.text('Galpón 3'), findsNothing);
    expect(find.text('Galpón 4'), findsNothing);
    await tester.tap(find.text('Galpón 1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    navigator.pushReplacementNamed(AppRoutes.finanzas);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar Operación'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    expect(find.text('Galpón 1'), findsWidgets);
    expect(find.text('Galpón 2'), findsWidgets);
    expect(find.text('Galpón 3'), findsNothing);
    expect(find.text('Galpón 4'), findsNothing);
  });

  testWidgets('finanzas muestra gastos y flujos detallados', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState.instance..ensureSeeded();
    state.transacciones.clear();
    for (final transaction in [
      (CategoriaFinanciera.ventaHuevos, 100000.0),
      (CategoriaFinanciera.alimentos, 20000.0),
      (CategoriaFinanciera.salud, 10000.0),
      (CategoriaFinanciera.infraestructura, 10000.0),
    ]) {
      state.addTransaccion(
        TransaccionFinanciera(
          id: state.nextTransaccionId(),
          fecha: '21/10/2026',
          galpon: 'Galpón 1',
          concepto: transaction.$1.label,
          categoria: transaction.$1,
          monto: transaction.$2,
          estado: 'Completado',
        ),
      );
    }
    state.addTransaccion(
      TransaccionFinanciera(
        id: state.nextTransaccionId(),
        fecha: '21/10/2026',
        galpon: 'Galpón 2',
        concepto: 'Registro exclusivo del galpón 2',
        categoria: CategoriaFinanciera.alimentos,
        monto: 5000,
        estado: 'Completado',
      ),
    );

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.finanzas);
    await tester.pumpAndSettle();

    expect(find.text('Flujo de Efectivo Mensual'), findsOneWidget);
    expect(find.text('Distribución de Gastos'), findsOneWidget);
    expect(find.text('Distribución de Flujos Detallados'), findsNothing);
    expect(find.text('Buscar por galpón...'), findsOneWidget);
    expect(find.byType(SegmentedButton<String>), findsNothing);
    expect(find.text('Registro exclusivo del galpón 2'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Galpón 1');
    await tester.pumpAndSettle();
    expect(find.text('ALIMENTOS'), findsWidgets);
    expect(find.text('SALUD Y VACUNAS'), findsWidgets);
    expect(find.text('Registro exclusivo del galpón 2'), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'Galpón 2');
    await tester.pumpAndSettle();
    expect(find.text('Registro exclusivo del galpón 2'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
