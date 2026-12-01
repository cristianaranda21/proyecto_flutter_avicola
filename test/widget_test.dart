// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_avicola/main.dart';
import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/routes.dart';
import 'package:app_avicola/theme/app_theme.dart';

const _routes = [
  AppRoutes.login,
  AppRoutes.dashboard,
  AppRoutes.users,
  AppRoutes.lotes,
  AppRoutes.produccion,
  AppRoutes.clasificacion,
  AppRoutes.mortalidad,
  AppRoutes.morbilidad,
  AppRoutes.tratamiento,
  AppRoutes.reportes,
  AppRoutes.finanzas,
  AppRoutes.notificaciones,
  AppRoutes.profile,
  AppRoutes.configuracion,
];

Future<void> _visitAllRoutes(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final frameworkErrors = <FlutterErrorDetails>[];
  final previousErrorHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    frameworkErrors.add(details);
    previousErrorHandler?.call(details);
  };
  addTearDown(() => FlutterError.onError = previousErrorHandler);

  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  final initialException = tester.takeException();
  if (frameworkErrors.isNotEmpty) {
    debugPrint(frameworkErrors.map((error) => error.toString()).join('\n'));
    frameworkErrors.clear();
  }
  if (initialException != null) debugPrint(initialException.toString());
  expect(initialException, isNull, reason: 'Initial route at $size');

  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  for (final route in _routes) {
    navigator.pushReplacementNamed(route);
    await tester.pumpAndSettle();
    final exception = tester.takeException();
    if (frameworkErrors.isNotEmpty) {
      debugPrint(frameworkErrors.map((error) => error.toString()).join('\n'));
      frameworkErrors.clear();
    }
    if (exception != null) debugPrint(exception.toString());
    expect(exception, isNull, reason: 'Route $route failed');
    if (AppRoutes.titles.containsKey(route)) {
      expect(
        find.text(AppRoutes.titles[route]!),
        findsWidgets,
        reason: 'Route $route did not render its title',
      );
    }
  }
}

void main() {
  testWidgets('all app routes build on desktop', (WidgetTester tester) async {
    await _visitAllRoutes(tester, const Size(1440, 1000));
  });

  testWidgets('all app routes build on mobile', (WidgetTester tester) async {
    await _visitAllRoutes(tester, const Size(390, 844));
  });

  testWidgets('all app routes build on compact mobile', (
    WidgetTester tester,
  ) async {
    await _visitAllRoutes(tester, const Size(320, 568));
  });

  testWidgets('app opens on the landing home', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('AVISENA COL'), findsOneWidget);
    expect(find.text('¡Bienvenido!'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('dashboard shows logo and instructor role in green', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppState.instance.login(AppRole.admin);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.dashboard);
    await tester.pumpAndSettle();

    expect(find.text('AVISENA'), findsWidgets);
    expect(find.text('INSTRUCTOR LÍDER'), findsOneWidget);
    final roleLabel = tester.widget<Text>(find.text('INSTRUCTOR LÍDER'));
    expect(roleLabel.style?.color, AppColors.primary);
    expect(
      find.byWidgetPredicate((widget) => widget is SvgPicture),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('landing login button opens login screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final loginButton = find.widgetWithText(ElevatedButton, 'Iniciar sesión');
    expect(loginButton, findsOneWidget);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('AVISENA COL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('finance history refreshes when a transaction is registered', (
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
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.finanzas);
    await tester.pumpAndSettle();

    const concept = 'Ingreso de prueba visible';
    state.addTransaccion(
      TransaccionFinanciera(
        id: state.nextTransaccionId(),
        fecha: '21/10/2026',
        galpon: 'Galpón 1',
        concepto: concept,
        categoria: CategoriaFinanciera.ventaHuevos,
        monto: 125000,
        estado: 'Completado',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(concept), findsOneWidget);
  });

  testWidgets('password recovery completes the three-step demo flow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushNamed(AppRoutes.login);
    await tester.pumpAndSettle();

    final recovery = find.text('¿Olvidaste tu contraseña?');
    await tester.ensureVisible(recovery);
    await tester.tap(recovery);
    await tester.pumpAndSettle();

    expect(find.text('Recuperar Contraseña'), findsOneWidget);
    expect(find.text('Volver al inicio de sesión'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'correo-invalido');
    await tester.tap(find.text('ENVIAR CÓDIGO'));
    await tester.pumpAndSettle();
    expect(find.text('Correo electrónico no válido'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'usuario@granja.com');
    await tester.tap(find.text('ENVIAR CÓDIGO'));
    await tester.pumpAndSettle();

    expect(find.text('VERIFICAR CÓDIGO'), findsOneWidget);
    expect(find.text('CÓDIGO DE SEGURIDAD'), findsOneWidget);
    expect(find.textContaining('no se envía correo'), findsOneWidget);
    expect(find.textContaining('123456'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '000000');
    await tester.tap(find.text('VERIFICAR CÓDIGO'));
    await tester.pumpAndSettle();
    expect(find.text('Código incorrecto'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '123456');
    await tester.tap(find.text('VERIFICAR CÓDIGO'));
    await tester.pumpAndSettle();
    expect(find.text('Crear nueva contraseña'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'aves2026');
    await tester.enterText(find.byType(TextField).last, 'aves2025');
    await tester.tap(find.text('CAMBIAR CONTRASEÑA'));
    await tester.pumpAndSettle();
    expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'aves2026');
    await tester.tap(find.text('CAMBIAR CONTRASEÑA'));
    await tester.pumpAndSettle();

    expect(find.text('Prueba de recuperación finalizada'), findsOneWidget);
    expect(find.textContaining('La contraseña no se modificó'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sidebar options click and navigate correctly', (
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
    navigator.pushReplacementNamed(AppRoutes.dashboard);
    await tester.pumpAndSettle();

    // 1. Open Registros dropdown
    final registrosHeader = find.text('Registros');
    expect(registrosHeader, findsWidgets);
    await tester.tap(registrosHeader.first);
    await tester.pumpAndSettle();

    // 2. Click Producción Diaria
    final prodOption = find.text('Producción Diaria');
    expect(prodOption, findsWidgets);
    await tester.tap(prodOption.first);
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.titles[AppRoutes.produccion]!), findsWidgets);

    // 3. Click Clasificación Huevos
    final clasifOption = find.text('Clasificación Huevos');
    expect(clasifOption, findsWidgets);
    await tester.tap(clasifOption.first);
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.titles[AppRoutes.clasificacion]!), findsWidgets);

    // 4. Click Mortalidad
    final mortOption = find.text('Mortalidad');
    expect(mortOption, findsWidgets);
    await tester.tap(mortOption.first);
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.titles[AppRoutes.mortalidad]!), findsWidgets);

    // 5. Click Morbilidad
    final morbOption = find.text('Morbilidad');
    expect(morbOption, findsWidgets);
    await tester.tap(morbOption.first);
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.titles[AppRoutes.morbilidad]!), findsWidgets);

    // 6. Click Tratamiento
    final tratOption = find.text('Tratamiento');
    expect(tratOption, findsWidgets);
    await tester.tap(tratOption.first);
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.titles[AppRoutes.tratamiento]!), findsWidgets);

    // 7. Click Reportes
    final repOption = find.text('Reportes');
    expect(repOption, findsWidgets);
    await tester.tap(repOption.first);
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.titles[AppRoutes.reportes]!), findsWidgets);

    // 8. Click Finanzas
    final finOption = find.text('Finanzas');
    expect(finOption, findsWidgets);
    await tester.tap(finOption.first);
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.titles[AppRoutes.finanzas]!), findsWidgets);

    // 9. Click Notificaciones
    final notifOption = find.text('Notificaciones');
    expect(notifOption, findsWidgets);
    await tester.tap(notifOption.first);
    await tester.pumpAndSettle();
    expect(
      find.text(AppRoutes.titles[AppRoutes.notificaciones]!),
      findsWidgets,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile bottom navigation opens its matching screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    AppState.instance.login(AppRole.admin);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.dashboard);
    await tester.pumpAndSettle();

    final mobileAppBar = find.byType(AppBar);
    expect(
      find.descendant(of: mobileAppBar, matching: find.text('Inicio')),
      findsOneWidget,
    );
    expect(find.text('Producción'), findsWidgets);
    expect(find.text('Clasificación'), findsWidgets);
    expect(find.text('Mortalidad'), findsWidgets);
    expect(find.text('Morbilidad'), findsWidgets);
    expect(find.text('Módulos'), findsNothing);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: mobileAppBar, matching: find.text('Inicio')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('mobile-nav-${AppRoutes.produccion}')),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppRoutes.titles[AppRoutes.produccion]!), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Producción Diaria'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('mobile-nav-${AppRoutes.clasificacion}')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Clasificación de Huevos'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.menu).first);
    await tester.pumpAndSettle();
    expect(find.text('Administrar lotes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile bottom navigation retains morbidity shortcut', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.dashboard);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('mobile-nav-${AppRoutes.morbilidad}')),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppRoutes.titles[AppRoutes.morbilidad]!), findsWidgets);
    await tester.tap(find.byIcon(Icons.menu).first);
    await tester.pumpAndSettle();
    expect(find.text('Administrar lotes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new lot form fits mobile and saves certificate selection', (
    WidgetTester tester,
  ) async {
    final previousFilePicker = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _FakeFilePicker();
    addTearDown(() => FilePickerPlatform.instance = previousFilePicker);

    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    AppState.instance.login(AppRole.admin);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.lotes);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar nuevo galpón'));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo Galpón'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final dateButton = find.byTooltip('Seleccionar fecha');
    await tester.ensureVisible(dateButton);
    await tester.tap(dateButton);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .first,
    );
    await tester.pumpAndSettle();

    final timeButton = find.byTooltip('Seleccionar hora');
    await tester.ensureVisible(timeButton);
    await tester.tap(timeButton);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(TimePickerDialog),
            matching: find.byType(TextButton),
          )
          .first,
    );
    await tester.pumpAndSettle();

    final certificateButton = find.text('Seleccionar archivo');
    await tester.ensureVisible(certificateButton);
    await tester.tap(certificateButton);
    await tester.pumpAndSettle();
    expect(find.text('certificado.pdf'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    final savedLote = AppState.instance.lotes.last;
    expect(savedLote.certificados, isTrue);
    expect(savedLote.certificadoNombre, 'certificado.pdf');
    expect(savedLote.certificadoContenido, [1, 2, 3]);
    expect(find.text('certificado.pdf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('user search matches names, email addresses, and documents', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    AppState.instance.login(AppRole.admin);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.users);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).last,
      'maria@sena.edu.co',
    );
    await tester.pumpAndSettle();

    expect(find.text('1 registros encontrados'), findsOneWidget);
    expect(find.text('Maria Rojas'), findsOneWidget);
    expect(find.text('David Ruano'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports summary stays in two columns and follows the language', (
    WidgetTester tester,
  ) async {
    final state = AppState.instance;
    state.setLanguage('Español (Colombia - SENA)');
    addTearDown(() => state.setLanguage('Español (Colombia - SENA)'));

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushReplacementNamed(AppRoutes.reportes);
    await tester.pumpAndSettle();

    final summaryGrid = tester.widget<GridView>(find.byType(GridView).first);
    final delegate =
        summaryGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 2);
    expect(find.text('Resumen del reporte'), findsOneWidget);

    state.setLanguage('English (United States)');
    expect(state.languageCode, 'en');
    await tester.pumpAndSettle();
    expect(find.text('Reports'), findsWidgets);
    expect(find.text('Report Summary'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeFilePicker extends FilePickerPlatform {
  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    return _FakePlatformFile(Uint8List.fromList([1, 2, 3]));
  }
}

final class _FakePlatformFile extends PlatformFile {
  _FakePlatformFile(this.content);

  final Uint8List content;

  @override
  String get name => 'certificado.pdf';

  @override
  Uri get uri => Uri.dataFromBytes(content);

  @override
  get xFile => throw UnimplementedError();

  @override
  int? lengthSync() => content.length;

  @override
  Future<int?> length() async => content.length;

  @override
  Future<Uint8List> readAsBytes() async => content;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(content);
}
