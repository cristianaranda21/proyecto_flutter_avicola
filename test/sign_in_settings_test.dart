import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.loadSettings();
    AppState.instance.logout();
  });

  testWidgets('incorrect admin password shows the styled access error', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(AppRoutes.login);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'admin');
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.tap(find.text('INICIAR SESIÓN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('¡Acceso denegado!'), findsOneWidget);
    expect(AppState.instance.isAuthenticated, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin can sign in with password 12345', (tester) async {
    await tester.pumpWidget(const MyApp());
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(AppRoutes.login);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'admin');
    await tester.enterText(find.byType(TextField).last, '12345');
    await tester.tap(find.text('INICIAR SESIÓN'));
    await tester.pumpAndSettle();

    expect(AppState.instance.isAdmin, isTrue);
    expect(find.textContaining('¡Bienvenido,'), findsOneWidget);
  });

  test(
    'light and dark themes and configured entry time persist when settings reload',
    () async {
      final state = AppState.instance;
      state.setThemeMode(ThemeMode.dark);
      state.setDefaultEntryTime('06:45');
      await state.saveSettings();

      state.setThemeMode(ThemeMode.light);
      state.setDefaultEntryTime('08:00');
      await state.loadSettings();

      expect(state.themeMode, ThemeMode.dark);
      expect(state.defaultEntryTime, '06:45');

      state.setThemeMode(ThemeMode.light);
      await state.saveSettings();
      state.setThemeMode(ThemeMode.dark);
      await state.loadSettings();

      expect(state.themeMode, ThemeMode.light);
    },
  );
}
