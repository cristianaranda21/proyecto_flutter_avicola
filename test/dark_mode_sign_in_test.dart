import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_avicola/data/app_state.dart';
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
}
