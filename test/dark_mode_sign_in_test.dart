import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';
import 'package:app_avicola/theme/app_theme.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.loadSettings();
    AppState.instance.logout();
    AppState.instance.setThemeMode(ThemeMode.dark);
  });

  testWidgets('login and password recovery use dark theme surfaces', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(AppRoutes.login);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      AppColors.backgroundDark,
    );

    final recoveryLink = find.text('¿Olvidaste tu contraseña?');
    await tester.ensureVisible(recoveryLink);
    await tester.tap(recoveryLink);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      AppColors.backgroundDark,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                AppColors.sidebarDark,
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('landing home, info card, and menu use dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      AppColors.backgroundDark,
    );
    expect(
      tester.widget<Text>(find.text('AVISENA COL')).style?.color,
      AppColors.textDarkTheme,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                AppColors.sidebarDark,
      ),
      findsNWidgets(2),
    );

    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Drawer>(find.byType(Drawer)).backgroundColor,
      AppColors.sidebarDark,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('classification wizard keeps its cards dark in dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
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
    navigator.pushReplacementNamed(AppRoutes.clasificacion);
    await tester.pumpAndSettle();

    final startClassification = find.textContaining('Clasificar Producción');
    await tester.ensureVisible(startClassification);
    await tester.tap(startClassification);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Clasificar').first);
    await tester.pumpAndSettle();

    final surface = AppTheme.darkTheme.colorScheme.surface;
    for (final tipo in ['C', 'B', 'A']) {
      final darkCard = find.ancestor(
        of: find.text('Tipo $tipo'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).color == surface,
        ),
      );
      expect(darkCard, findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
