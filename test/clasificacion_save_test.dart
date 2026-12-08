import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets(
    'saving a classification shows success without framework errors',
    (WidgetTester tester) async {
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
      navigator.pushReplacementNamed(AppRoutes.clasificacion);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clasificar Producción (1)'));
      await tester.pumpAndSettle();

      expect(
        find.text('Seleccionar Producción para Clasificar'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Clasificar'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(1), '30');
      final continueButton = find.text('CONTINUAR →');
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      expect(find.text('2. Información General y Cierre'), findsOneWidget);
      await tester.tap(find.text('FINALIZAR Y GUARDAR'));
      await tester.pumpAndSettle();

      expect(find.text('¡REGISTRO EXITOSO!'), findsOneWidget);
      expect(AppState.instance.clasificaciones, hasLength(1));
      expect(
        AppState.instance.clasificaciones.first.produccionId,
        AppState.instance.producciones.first.id,
      );
      expect(find.text('Ir a Producción'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
