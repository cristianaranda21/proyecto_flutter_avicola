import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets('saving morbidity adds it to the history', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    AppState.instance.login(AppRole.admin);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.morbilidad);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar Nueva Morbilidad'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Describe los síntomas observados...'),
      'Tos persistente',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Tos persistente'), findsOneWidget);
    expect(find.text('Registro de morbilidad guardado'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
