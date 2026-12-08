/// Configuración de conexión con el backend Django / PostgreSQL en Render.
///
/// Para conectar en compilación o ejecución, define:
/// `--dart-define=API_BASE_URL=https://tu-servicio.onrender.com/api`
/// `--dart-define=USE_REMOTE_API=true`
class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
    this.useRemoteApi = false,
    this.timeout = const Duration(seconds: 30),
  });

  /// URL base por defecto compilada mediante `--dart-define=API_BASE_URL=...`.
  static const String envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Bandera compilada mediante `--dart-define=USE_REMOTE_API=true`.
  static const bool envUseRemoteApi = bool.fromEnvironment(
    'USE_REMOTE_API',
    defaultValue: false,
  );

  factory ApiConfig.fromEnvironment() {
    final trimmed = envBaseUrl.trim();
    return ApiConfig(
      baseUrl: trimmed,
      useRemoteApi: envUseRemoteApi && trimmed.isNotEmpty,
    );
  }

  final String baseUrl;
  final bool useRemoteApi;
  final Duration timeout;

  bool get isConfigured => useRemoteApi && normalizedBaseUrl.isNotEmpty;

  String get normalizedBaseUrl {
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  ApiConfig copyWith({
    String? baseUrl,
    bool? useRemoteApi,
    Duration? timeout,
  }) {
    return ApiConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      useRemoteApi: useRemoteApi ?? this.useRemoteApi,
      timeout: timeout ?? this.timeout,
    );
  }

  /// Rutas REST estándar alineadas con el backend de Avicola_next (Django + Render).
  static const String healthEndpoint = '/health/';
  static const String loginEndpoint = '/auth/login/';
  static const String refreshTokenEndpoint = '/auth/refresh/';
  static const String meEndpoint = '/auth/me/';
  static const String logoutEndpoint = '/auth/logout/';

  static const String usersEndpoint = '/users/';
  static const String galponesEndpoint = '/galpones/';
  static const String lotesEndpoint = '/lotes/';
  static const String produccionEndpoint = '/produccion/';
  static const String alimentosEndpoint = '/alimentos/';
  static const String clasificacionEndpoint = '/clasificacion/';
  static const String mortalidadEndpoint = '/mortalidad/';
  static const String morbilidadEndpoint = '/morbilidad/';
  static const String tratamientosEndpoint = '/tratamientos/';
  static const String finanzasEndpoint = '/finanzas/';
  static const String notificacionesEndpoint = '/notificaciones/';
  static const String notificacionesMarkAllEndpoint =
      '/notificaciones/mark-all-read/';
}
