import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets('producción completa la línea genética según el galpón', (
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
        .pushReplacementNamed(AppRoutes.produccion);
    await tester.pumpAndSettle();
    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    expect(
      find.text(
        'Conversión Alimenticia (CA) — ${meses[DateTime.now().month - 1]}',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Nuevo Registro'));
    await tester.pumpAndSettle();

    final dropdowns = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(DropdownButtonFormField<String>),
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(dropdowns.at(2))
          .initialValue,
      'Hy-Line Brown',
    );

    await tester.tap(dropdowns.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galpón 2').last);
    await tester.pumpAndSettle();

    final updatedDropdowns = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(DropdownButtonFormField<String>),
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(updatedDropdowns.at(2))
          .initialValue,
      'Lohmann Brown',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('el formulario de alimento se adapta a pantalla móvil', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState.instance..ensureSeeded();
    state.login(AppRole.admin);
    state.setThemeMode(ThemeMode.dark);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.produccion);
    await tester.pumpAndSettle();
    final manageButton = find.text('Gestionar Alimento');
    await tester.ensureVisible(manageButton);
    await tester.tap(manageButton);
    await tester.pumpAndSettle();

    expect(find.text('REGISTRAR ALIMENTO SUMINISTRADO'), findsOneWidget);
    expect(find.textContaining('ACUMULADO —'), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(Dialog).first));
    final darkPanel = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).color ==
              theme.colorScheme.surfaceContainerHighest,
    );
    expect(darkPanel, findsNWidgets(3));
    final dialogFields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    expect(tester.getRect(dialogFields.first).width, lessThan(390));

    final materialAppBeforeAlimento = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    final initialTotal = state.alimentoConsumidoHoy;
    await tester.enterText(dialogFields.last, '250.5');
    await tester.tap(find.text('+ Agregar al Mes'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)),
      same(materialAppBeforeAlimento),
    );
    expect(find.text('ENTRADAS REGISTRADAS (1)'), findsOneWidget);
    expect(find.text('250.5 kg'), findsOneWidget);
    expect(state.alimentoConsumidoHoy, initialTotal + 250.5);

    final editEntryButton = find.byTooltip('Editar entrada');
    await tester.ensureVisible(editEntryButton);
    await tester.tap(editEntryButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '300',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('300.0 kg'), findsOneWidget);
    expect(state.alimentoConsumidoHoy, initialTotal + 300);

    final deleteEntryButton = find.byTooltip('Eliminar entrada');
    await tester.ensureVisible(deleteEntryButton);
    await tester.tap(deleteEntryButton);
    await tester.pumpAndSettle();
    expect(find.text('ENTRADAS REGISTRADAS (0)'), findsOneWidget);
    expect(find.text('300.0 kg'), findsNothing);
    expect(state.alimentoConsumidoHoy, initialTotal);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'flujo completo: produccion -> clasificar con huevos buenos -> clasificacion -> finanzas con ingreso',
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

      // 1. Ir a Producción
      navigator.pushReplacementNamed(AppRoutes.produccion);
      await tester.pumpAndSettle();

      expect(find.text('Producción Diaria'), findsWidgets);

      // Encontrar botón Clasificar en la tabla de producciones pendientes
      final clasificarBtn = find
          .widgetWithText(ElevatedButton, 'Clasificar')
          .first;
      expect(clasificarBtn, findsOneWidget);

      await tester.ensureVisible(clasificarBtn);
      await tester.pumpAndSettle();
      await tester.tap(clasificarBtn);
      await tester.pumpAndSettle();

      // 2. Verificar que nos mandó a Clasificación con el diálogo/tabla abierto
      expect(find.text('Registro de Clasificación de Huevos'), findsWidgets);
      expect(find.text('1. Clasificación de Huevos'), findsOneWidget);
      expect(
        find.textContaining('Huevos buenos de Producción:'),
        findsOneWidget,
      );

      // Ingresar huevos para continuar
      await tester.enterText(find.byType(TextField).at(1), '1181');
      await tester.tap(find.text('CONTINUAR →'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No puedes clasificar más huevos que los 1180'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).at(1), '60');
      await tester.tap(find.text('CONTINUAR →'));
      await tester.pumpAndSettle();

      // Guardar clasificación
      expect(find.text('2. Información General y Cierre'), findsOneWidget);
      await tester.tap(find.text('FINALIZAR Y GUARDAR'));
      await tester.pumpAndSettle();

      // Verificar notificación de guardado
      expect(find.text('¡Registro guardado!'), findsWidgets);

      final clasificacion = state.clasificaciones.first;
      expect(clasificacion.produccionId, state.producciones.first.id);
      expect(
        state.isProduccionClasificada(state.producciones.first.id),
        isTrue,
      );
      expect(
        state.transacciones.where(
          (transaccion) => transaccion.clasificacionId == clasificacion.id,
        ),
        isEmpty,
      );

      navigator.pushReplacementNamed(AppRoutes.produccion);
      await tester.pumpAndSettle();
      expect(
        find.text('No hay producciones pendientes de clasificar.'),
        findsOneWidget,
      );

      navigator.pushReplacementNamed(AppRoutes.clasificacion);
      await tester.pumpAndSettle();

      // Verificar los 4 iconos de acción en el historial (Editar, $ Finanzas, Ver detalle, Eliminar)
      expect(find.byTooltip('Editar clasificación'), findsOneWidget);
      expect(find.byTooltip('Mandar a Finanzas'), findsOneWidget);
      expect(find.byIcon(Icons.attach_money), findsOneWidget);
      expect(find.byTooltip('Ver detalle'), findsOneWidget);
      expect(find.byTooltip('Eliminar Registro'), findsOneWidget);
      expect(find.text('Ir a Producción'), findsOneWidget);

      // Verificar modal de detalle vinculado a Producción
      final detalleBtn = find.byTooltip('Ver detalle').first;
      await tester.ensureVisible(detalleBtn);
      await tester.tap(detalleBtn);
      await tester.pumpAndSettle();
      expect(
        find.text('Detalle de Clasificación ${clasificacion.id}'),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'Producción vinculada: ${clasificacion.produccionId}',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();

      final editButton = find.byTooltip('Editar clasificación').first;
      await tester.ensureVisible(editButton);
      await tester.tap(editButton);
      await tester.pumpAndSettle();

      // Al editar en el historial, no se pueden agregar más huevos que los vinculados en Producción.
      await tester.enterText(find.byType(TextField).at(1), '1181');
      await tester.tap(find.text('CONTINUAR →'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No puedes clasificar más huevos que los 1180'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField).at(1), '60');
      await tester.tap(find.text('CONTINUAR →'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('FINALIZAR Y GUARDAR'));
      await tester.pumpAndSettle();
      expect(state.clasificaciones, hasLength(1));
      expect(
        state.clasificaciones.first.produccionId,
        clasificacion.produccionId,
      );

      // 3. Probar botón "Mandar a Finanzas"
      final mandarFinanzasBtn = find.byTooltip('Mandar a Finanzas').first;
      expect(mandarFinanzasBtn, findsOneWidget);

      await tester.ensureVisible(mandarFinanzasBtn);
      await tester.pumpAndSettle();
      await tester.tap(mandarFinanzasBtn);
      await tester.pumpAndSettle();

      // El ingreso queda pendiente hasta confirmar el formulario en Finanzas.
      expect(find.text('Registrar Operación'), findsWidgets);
      final conceptoField = tester.widget<TextField>(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(TextField),
            )
            .first,
      );
      expect(conceptoField.controller!.text, 'Venta de huevos');
      expect(find.text('Detalle de venta por clasificación'), findsOneWidget);
      expect(find.text('HUEVOS'), findsWidgets);
      expect(find.text('PANALES'), findsWidgets);
      expect(find.text('EN RESERVA'), findsWidgets);
      expect(find.text('PRECIO PANAL'), findsWidgets);
      expect(find.text('SUBTOTAL'), findsWidgets);
      expect(find.text('Tipo C'), findsWidgets);
      expect(
        find.text(Formatters.currency(Clasificacion.precios['C']!)),
        findsWidgets,
      );
      expect(state.transacciones, isEmpty);
      for (final tipo in Clasificacion.tipoKeys) {
        final cantidad = clasificacion.tipos[tipo] ?? 0;
        if (cantidad == 0) continue;
        final panales = cantidad ~/ 30;
        final precio = Clasificacion.precios[tipo] ?? 0;
        expect(find.text('Tipo $tipo'), findsWidgets);
        expect(find.text('$cantidad uds'), findsWidgets);
        expect(find.text('$panales'), findsWidgets);
        expect(find.text(Formatters.currency(precio)), findsWidgets);
        expect(find.text(Formatters.currency(panales * precio)), findsWidgets);
      }

      await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Historial Financiero'), findsOneWidget);
      expect(find.text('Venta de huevos'), findsOneWidget);
      final ingreso = state.transacciones.singleWhere(
        (transaccion) => transaccion.clasificacionId == clasificacion.id,
      );
      expect(ingreso.fecha, clasificacion.fecha);
      expect(ingreso.galpon, clasificacion.galpon);
      expect(ingreso.monto, clasificacion.totalDinero.toDouble());
      expect(
        tester.getRect(find.text('Clasificación (Tipo)')).bottom,
        lessThanOrEqualTo(1000),
      );

      expect(find.text('¡Registro guardado!'), findsWidgets);
    },
  );
}
