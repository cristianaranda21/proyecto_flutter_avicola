import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'theme/app_theme.dart';
import 'data/app_state.dart';
import 'routes.dart';
import 'screens/landing_page.dart';
import 'screens/sign_in_page.dart';
import 'screens/dashboard_page.dart';
import 'screens/users_page.dart';
import 'screens/lotes_page.dart';
import 'screens/produccion_page.dart';
import 'screens/clasificacion_page.dart';
import 'screens/mortalidad_page.dart';
import 'screens/morbilidad_page.dart';
import 'screens/tratamiento_page.dart';
import 'screens/reportes_page.dart';
import 'screens/finanzas_page.dart';
import 'screens/notificaciones_page.dart';
import 'screens/profile_page.dart';
import 'screens/configuracion_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.loadSettings();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance.themeModeListenable,
      builder: (context, _) {
        return MaterialApp(
          title: 'AVISENA COL',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: AppState.instance.themeMode,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
          initialRoute: AppRoutes.landing,
          routes: {
            AppRoutes.landing: (context) => const LandingPage(),
            AppRoutes.login: (context) => const LoginPage(),
            AppRoutes.dashboard: (context) => const DashboardPage(),
            AppRoutes.users: (context) => const UsersPage(),
            AppRoutes.lotes: (context) => const LotesPage(),
            AppRoutes.produccion: (context) => const ProduccionPage(),
            AppRoutes.clasificacion: (context) => const ClasificacionPage(),
            AppRoutes.mortalidad: (context) => const MortalidadPage(),
            AppRoutes.morbilidad: (context) => const MorbilidadPage(),
            AppRoutes.tratamiento: (context) => const TratamientoPage(),
            AppRoutes.reportes: (context) => const ReportesPage(),
            AppRoutes.finanzas: (context) => const FinanzasPage(),
            AppRoutes.notificaciones: (context) => const NotificacionesPage(),
            AppRoutes.profile: (context) => const ProfilePage(),
            AppRoutes.configuracion: (context) => const ConfiguracionPage(),
          },
        );
      },
    );
  }
}
