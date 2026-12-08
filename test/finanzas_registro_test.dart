import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets('la venta registrada aparece en el historial financiero', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState.instance..ensureSeeded();
    state.login(AppRole.admin);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.finanzas);
    await tester.pumpAndSettle();

    final registerButton = find.text('Registrar Operación');
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    const concept = 'Venta de huevos del galpón';
    final fields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), concept);
    await tester.enterText(fields.at(3), '150000');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    expect(state.transacciones.first.concepto, concept);
    expect(state.transacciones.first.galpon, 'Galpón 1');
    expect(find.text(concept), findsOneWidget);
    final rowRect = tester.getRect(find.text(concept));
    expect(rowRect.top, lessThan(1000));
    expect(rowRect.bottom, greaterThan(0));

    final editButton = find.byTooltip('Editar operación');
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    expect(find.text('Editar Operación'), findsOneWidget);
    final editFields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(editFields.at(0), 'Venta de huevos');
    await tester.enterText(editFields.at(3), '180000');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    expect(state.transacciones.first.concepto, 'Venta de huevos');
    expect(state.transacciones.first.monto, 180000);
    expect(find.text('Venta de huevos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'permite asociar una operación a ninguna ubicación o a un galpón',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState.instance..ensureSeeded();
      state.login(AppRole.admin);

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacementNamed(AppRoutes.finanzas);
      await tester.pumpAndSettle();

      Future<void> openRegisterDialog() async {
        final registerButton = find.text('Registrar Operación');
        await tester.ensureVisible(registerButton);
        await tester.tap(registerButton);
        await tester.pumpAndSettle();
      }

      Future<void> registerOperation(String location, String concept) async {
        await openRegisterDialog();
        final locationField = find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(DropdownButtonFormField<String>),
            )
            .first;
        await tester.tap(locationField);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Lote ${state.lotes.first.id} · ${state.lotes.first.galpon}',
          ),
          findsNothing,
        );
        await tester.tap(find.text(location).last);
        await tester.pumpAndSettle();

        final fields = find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(fields.at(0), concept);
        await tester.enterText(fields.at(3), '150000');
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
      }

      await registerOperation('Ninguno', 'Operación sin ubicación');
      expect(state.transacciones.first.galpon, 'Ninguno');

      await registerOperation('Galpón 2', 'Operación de galpón');
      expect(state.transacciones.first.galpon, 'Galpón 2');
      expect(tester.takeException(), isNull);
    },
  );
}
