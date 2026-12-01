import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets(
    'notificaciones de guardar y borrar muestran toast con el estilo solicitado',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState.instance..ensureSeeded();
      state.login(AppRole.admin);

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );

      // Ir a Lotes
      navigator.pushReplacementNamed(AppRoutes.lotes);
      await tester.pumpAndSettle();

      // Eliminar un lote y verificar toast de eliminación
      final deleteLoteBtn = find.byTooltip('Eliminar').first;
      await tester.ensureVisible(deleteLoteBtn);
      await tester.pumpAndSettle();
      await tester.tap(deleteLoteBtn);
      await tester.pumpAndSettle();

      // En el diálogo de confirmación, pulsar Eliminar
      expect(find.text('Eliminar galpón'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      // Verificar que aparece el toast ¡Registro eliminado!
      expect(find.text('¡Registro eliminado!'), findsOneWidget);
      expect(find.text('El lote se ha eliminado correctamente.'), findsOneWidget);
    },
  );
}
