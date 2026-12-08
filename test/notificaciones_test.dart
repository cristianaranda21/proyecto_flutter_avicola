import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.loadSettings();
    AppState.instance
      ..logout()
      ..notificaciones.clear()
      ..lotes.clear()
      ..producciones.clear()
      ..tratamientos.clear()
      ..transacciones.clear()
      ..ensureSeeded();
  });

  testWidgets('notificaciones page filters by search, module, and read status', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState.instance;
    state.login(AppRole.admin);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.notificaciones);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Sincronizado con Galpón 1 y Galpón 2'),
      findsOneWidget,
    );
    expect(find.text('Alta Mortalidad: Galpón 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Silo A');
    await tester.pumpAndSettle();
    expect(find.text('Silo A: Nivel Bajo (15%)'), findsOneWidget);
    expect(find.text('Alta Mortalidad: Galpón 2'), findsNothing);

    await tester.tap(find.byTooltip('Limpiar búsqueda'));
    await tester.pumpAndSettle();
    expect(find.text('Alta Mortalidad: Galpón 2'), findsOneWidget);

    await tester.tap(find.textContaining('Críticas'));
    await tester.pumpAndSettle();
    expect(find.text('Alta Mortalidad: Galpón 2'), findsOneWidget);
    expect(find.text('Temp Crítica: Galpón 2 (32°C)'), findsNothing);

    await tester.tap(find.textContaining('Todas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar todo como leído'));
    await tester.pumpAndSettle();
    expect(state.unreadNotifications, 0);
    expect(find.text('Limpiar leídas'), findsOneWidget);

    await tester.tap(find.text('Limpiar leídas'));
    await tester.pumpAndSettle();
    expect(state.notificaciones, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('module actions generate linked notifications and dynamic role label', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState.instance;
    state.login(AppRole.aprendiz);
    final initialCount = state.notificaciones.length;

    state.addProduccion(
      ProduccionDiaria(
        id: state.nextProduccionId(),
        fecha: '08/12/2026',
        galpon: 'Galpón 1',
        lote: 'Lote A',
        linea: 'Hy-Line Brown',
        edadSemanas: 20,
        buenos: 100,
        rotos: 30,
        descarte: 5,
        trabajador: 'Aprendiz Sena',
      ),
    );
    state.addTratamiento(
      Tratamiento(
        id: state.nextTratamientoId(),
        medicamento: 'Vitamina AD3E',
        tipo: 'Vitamínico',
        ubicacion: 'Galpón 2',
        via: 'Agua',
        inicio: '08/12/2026',
        duracion: '5 días',
        diagnostico: 'Refuerzo',
        responsable: 'Maria Rojas',
        estado: 'Activo',
      ),
    );

    expect(state.notificaciones.length, initialCount + 2);
    expect(state.notificaciones[0].route, AppRoutes.tratamiento);
    expect(state.notificaciones[1].route, AppRoutes.produccion);
    expect(state.notificaciones[1].critica, isTrue);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.dashboard);
    await tester.pumpAndSettle();

    expect(find.text('APRENDIZ DE CONTRATO'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
