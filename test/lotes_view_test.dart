import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets('registro de galpones view details dialog renders on mobile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    AppState.instance.login(AppRole.admin);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.lotes);
    await tester.pumpAndSettle();

    expect(find.text('Lotes registrados'), findsOneWidget);
    expect(find.text('Total de aves'), findsOneWidget);

    final verButton = find.byTooltip('Ver detalles').first;
    await tester.ensureVisible(verButton);
    await tester.tap(verButton);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Información de ingreso'), findsOneWidget);
    expect(find.text('Documentación y seguimiento'), findsOneWidget);
    expect(find.text('Cerrar'), findsOneWidget);

    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.text('Información de ingreso'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registro de galpones view details works on narrow 320px phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    AppState.instance.login(AppRole.admin);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.lotes);
    await tester.pumpAndSettle();

    final verButton = find.byTooltip('Ver detalles').first;
    await tester.ensureVisible(verButton);
    await tester.tap(verButton);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Detalles: Galpón 1'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Editar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Editar Galpón'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
