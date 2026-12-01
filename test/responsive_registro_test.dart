import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  const registrations = [
    (AppRoutes.lotes, 'Agregar nuevo galpón'),
    (AppRoutes.clasificacion, 'Agregar Nueva Clasificación'),
    (AppRoutes.produccion, 'Nuevo Registro'),
    (AppRoutes.mortalidad, 'Nuevo Registro'),
    (AppRoutes.morbilidad, 'Agregar Nueva Morbilidad'),
    (AppRoutes.tratamiento, 'Agregar Nuevo Tratamiento'),
    (AppRoutes.finanzas, 'Registrar Operación'),
  ];

  for (final (route, addButton) in registrations) {
    testWidgets('$route registration dialog fits a mobile screen', (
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
          .pushReplacementNamed(route);
      await tester.pumpAndSettle();

      final addButtonFinder = find.text(addButton);
      await tester.ensureVisible(addButtonFinder);
      await tester.tap(addButtonFinder);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
