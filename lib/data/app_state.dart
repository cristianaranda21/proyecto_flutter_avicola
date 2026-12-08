import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../routes.dart';
import '../services/api_client.dart';
import '../services/api_config.dart';
import '../services/avicola_repository.dart';
import 'models.dart';

/// Single application store shared across all screens.
///
/// Funciona en modo local con datos iniciales de demostración y queda listo
/// para sincronizarse con la API REST / base de datos PostgreSQL en Render.
class AppState extends ChangeNotifier {
  AppState._() {
    _initRepositoryFromConfig();
  }
  static final AppState instance = AppState._();

  // ------------------------------------------------ Render API / Sync state
  ApiConfig _apiConfig = ApiConfig.fromEnvironment();
  ApiClient? _apiClient;
  AvicolaRepository? _repository;

  bool isSyncing = false;
  String? lastSyncError;
  DateTime? lastSyncedAt;

  ApiConfig get apiConfig => _apiConfig;
  String get renderApiUrl => _apiConfig.baseUrl;
  bool get useRemoteApi => _apiConfig.useRemoteApi;
  bool get isRemoteConfigured => _apiConfig.isConfigured;
  bool get isRemoteConnected => _repository != null && _apiConfig.isConfigured;

  String get serverStatusLabel {
    if (!isRemoteConfigured) {
      return 'Modo local (listo para Render)';
    }
    if (lastSyncError != null) {
      return 'Error de conexión con Render';
    }
    if (isSyncing) {
      return 'Sincronizando con Render...';
    }
    return 'Conectado a Render API';
  }

  void _initRepositoryFromConfig({AvicolaRepository? customRepository}) {
    if (customRepository != null) {
      _repository = customRepository;
      return;
    }
    if (_apiConfig.isConfigured) {
      _apiClient = ApiClient(
        config: _apiConfig,
        authToken: _session?.token,
      );
      _repository = RemoteAvicolaRepository(_apiClient!);
    } else {
      _apiClient = null;
      _repository = null;
    }
  }

  Future<void> configureRemoteApi({
    required String baseUrl,
    required bool enabled,
    AvicolaRepository? customRepository,
    bool persist = true,
  }) async {
    _apiConfig = _apiConfig.copyWith(
      baseUrl: baseUrl.trim(),
      useRemoteApi: enabled && baseUrl.trim().isNotEmpty,
    );
    lastSyncError = null;
    _initRepositoryFromConfig(customRepository: customRepository);
    if (persist) {
      await saveSettings();
    }
    notifyListeners();
  }

  Future<bool> testRemoteConnection() async {
    final repo = _repository;
    if (repo == null) {
      lastSyncError = 'Configura primero la URL del backend en Render.';
      notifyListeners();
      return false;
    }
    isSyncing = true;
    lastSyncError = null;
    notifyListeners();
    try {
      final ok = await repo.checkHealth();
      if (ok) {
        lastSyncedAt = DateTime.now();
      }
      return ok;
    } catch (error) {
      lastSyncError = error.toString();
      return false;
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<bool> syncFromRemote() async {
    final repo = _repository;
    if (repo == null) return false;
    isSyncing = true;
    lastSyncError = null;
    notifyListeners();
    try {
      final snapshot = await repo.fetchAllData();
      _applySnapshot(snapshot);
      lastSyncedAt = DateTime.now();
      return true;
    } catch (error) {
      lastSyncError = error.toString();
      return false;
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  void _applySnapshot(AvicolaSnapshot snapshot) {
    _seeded = true;
    users
      ..clear()
      ..addAll(snapshot.users);
    lotes
      ..clear()
      ..addAll(snapshot.lotes);
    producciones
      ..clear()
      ..addAll(snapshot.producciones);
    alimentosSuministrados
      ..clear()
      ..addAll(snapshot.alimentos);
    clasificaciones
      ..clear()
      ..addAll(snapshot.clasificaciones);
    mortalidades
      ..clear()
      ..addAll(snapshot.mortalidades);
    morbilidades
      ..clear()
      ..addAll(snapshot.morbilidades);
    tratamientos
      ..clear()
      ..addAll(snapshot.tratamientos);
    transacciones
      ..clear()
      ..addAll(snapshot.transacciones);
    notificaciones
      ..clear()
      ..addAll(snapshot.notificaciones);
  }

  void _syncMutation(Future<void> Function(AvicolaRepository repo) action) {
    final repo = _repository;
    if (repo == null) return;
    unawaited(() async {
      try {
        await action(repo);
        lastSyncError = null;
        lastSyncedAt = DateTime.now();
      } catch (error) {
        lastSyncError = error.toString();
        notifyListeners();
      }
    }());
  }

  // ---------------------------------------------------------------- session
  AppUserSession? _session;
  AppUserSession? get session => _session;
  bool get isAuthenticated => _session != null;
  bool get isAdmin => _session?.role == AppRole.admin;

  void login(AppRole role) {
    _session = AppUserSession.forRole(role);
    if (users.isEmpty) _seedUsers();
    notifyListeners();
  }

  Future<bool> loginWithRemote(String identifier, String password) async {
    final repo = _repository;
    if (repo == null) return false;
    isSyncing = true;
    lastSyncError = null;
    notifyListeners();
    try {
      final remoteSession = await repo.login(identifier, password);
      _session = remoteSession;
      _apiClient?.setAuthToken(remoteSession.token);
      final snapshot = await repo.fetchAllData();
      _applySnapshot(snapshot);
      lastSyncedAt = DateTime.now();
      return true;
    } catch (error) {
      lastSyncError = error.toString();
      return false;
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  void logout() {
    final repo = _repository;
    _session = null;
    _apiClient?.setAuthToken(null);
    if (repo != null) {
      unawaited(repo.logout().catchError((_) {}));
    }
    notifyListeners();
  }

  void updateProfile({required String name, required String email}) {
    final current = _session;
    if (current == null) return;
    _session = current.copyWith(name: name, email: email);
    notifyListeners();
  }

  final ValueNotifier<ThemeMode> themeModeListenable = ValueNotifier(
    ThemeMode.system,
  );
  ThemeMode get themeMode => themeModeListenable.value;
  set themeMode(ThemeMode mode) => themeModeListenable.value = mode;
  String language = 'Español (Colombia - SENA)';
  bool rememberSession = true;
  bool desktopNotifications = false;
  bool autoSave = true;
  String defaultEntryTime = '08:00';

  Future<void> loadSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final savedTheme = preferences.getString('settings.theme');
    themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedTheme,
      orElse: () => ThemeMode.system,
    );
    language =
        preferences.getString('settings.language') ??
        'Español (Colombia - SENA)';
    rememberSession = preferences.getBool('settings.rememberSession') ?? true;
    desktopNotifications =
        preferences.getBool('settings.desktopNotifications') ?? false;
    autoSave = preferences.getBool('settings.autoSave') ?? true;
    defaultEntryTime =
        preferences.getString('settings.defaultEntryTime') ?? '08:00';

    final savedUrl = preferences.getString('settings.apiBaseUrl');
    final savedRemote = preferences.getBool('settings.useRemoteApi');
    if (savedUrl != null || savedRemote != null) {
      final url = savedUrl ?? _apiConfig.baseUrl;
      final enabled = (savedRemote ?? _apiConfig.useRemoteApi) && url.isNotEmpty;
      _apiConfig = _apiConfig.copyWith(baseUrl: url, useRemoteApi: enabled);
      _initRepositoryFromConfig();
    }
    notifyListeners();
  }

  Future<void> saveSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await Future.wait([
      preferences.setString('settings.theme', themeMode.name),
      preferences.setString('settings.language', language),
      preferences.setBool('settings.rememberSession', rememberSession),
      preferences.setBool(
        'settings.desktopNotifications',
        desktopNotifications,
      ),
      preferences.setBool('settings.autoSave', autoSave),
      preferences.setString('settings.defaultEntryTime', defaultEntryTime),
      preferences.setString('settings.apiBaseUrl', _apiConfig.baseUrl),
      preferences.setBool('settings.useRemoteApi', _apiConfig.useRemoteApi),
    ]);
    if (saved.contains(false)) {
      throw Exception(
        'No se pudo guardar la configuración en este dispositivo.',
      );
    }
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    notifyListeners();
  }

  void setRememberSession(bool value) {
    rememberSession = value;
    notifyListeners();
  }

  void setDesktopNotifications(bool value) {
    desktopNotifications = value;
    notifyListeners();
  }

  void setAutoSave(bool value) {
    autoSave = value;
    notifyListeners();
  }

  void setDefaultEntryTime(String value) {
    defaultEntryTime = value;
    notifyListeners();
  }

  void resetSettings() {
    themeMode = ThemeMode.system;
    language = 'Español (Colombia - SENA)';
    rememberSession = true;
    desktopNotifications = false;
    autoSave = true;
    defaultEntryTime = '08:00';
    _apiConfig = ApiConfig.fromEnvironment();
    lastSyncError = null;
    _initRepositoryFromConfig();
    notifyListeners();
  }

  String get languageCode {
    if (language.startsWith('English')) return 'en';
    if (language.startsWith('Português')) return 'pt';
    return 'es';
  }

  // ------------------------------------------------------------ collections
  final List<StaffUser> users = [];
  final List<Lote> lotes = [];
  final List<ProduccionDiaria> producciones = [];
  final List<RegistroAlimentoSuministrado> alimentosSuministrados = [];
  final List<Clasificacion> clasificaciones = [];
  final List<Mortalidad> mortalidades = [];
  final List<Morbilidad> morbilidades = [];
  final List<Tratamiento> tratamientos = [];
  final List<TransaccionFinanciera> transacciones = [];
  final List<AppNotification> notificaciones = [];

  bool _seeded = false;

  /// Ensure demo data exists even when a screen is opened directly.
  void ensureSeeded() {
    if (_seeded) return;
    _seeded = true;
    _seedUsers();
    _seedLotes();
    _seedProduccion();
    _seedClasificacion();
    _seedMortalidad();
    _seedMorbilidad();
    _seedTratamientos();
    _seedFinanzas();
    _seedNotificaciones();
  }

  int _seq = 0;
  String _nextId(String prefix) {
    _seq++;
    return '$prefix-${_seq.toString().padLeft(4, '0')}';
  }

  // --------------------------------------------------------------- usuarios
  void _seedUsers() {
    if (users.isNotEmpty) return;
    final seed = [
      [
        'David Ruano',
        'david@sena.edu.co',
        '3001234567',
        '1001234567',
        'Instructor lider',
        'Pasto',
        '15/01/2026',
        true,
      ],
      [
        'Maria Rojas',
        'maria@sena.edu.co',
        '3109876543',
        '1009876543',
        'Instructor investigador',
        'Ipiales',
        '20/02/2026',
        true,
      ],
      [
        'Juan Perez',
        'juan@sena.edu.co',
        '3205554433',
        '1005554433',
        'Aprendiz de contrato',
        'Pasto',
        '01/03/2026',
        true,
      ],
      [
        'Ana Gómez',
        'ana@sena.edu.co',
        '3112223344',
        '1002223344',
        'Instructor lider',
        'Túquerres',
        '05/03/2026',
        false,
      ],
      [
        'Carlos Ruiz',
        'carlos@sena.edu.co',
        '3123334455',
        '1003334455',
        'Instructor investigador',
        'Pasto',
        '10/03/2026',
        true,
      ],
    ];
    for (final r in seed) {
      users.add(
        StaffUser(
          id: _nextId('USR'),
          name: r[0] as String,
          email: r[1] as String,
          phone: r[2] as String,
          document: r[3] as String,
          role: r[4] as String,
          residence: r[5] as String,
          joinDate: r[6] as String,
          active: r[7] as bool,
        ),
      );
    }
  }

  void addUser(StaffUser u) {
    users.add(u);
    _syncMutation((repo) => repo.createUser(u));
    notifyListeners();
  }

  void updateUser(StaffUser updated) {
    final index = users.indexWhere((u) => u.id == updated.id);
    if (index != -1) {
      users[index] = updated;
      _syncMutation((repo) => repo.updateUser(updated));
      notifyListeners();
    }
  }

  void removeUser(String id) {
    users.removeWhere((u) => u.id == id);
    _syncMutation((repo) => repo.deleteUser(id));
    notifyListeners();
  }

  String nextUserId() => _nextId('USR');

  // ----------------------------------------------------------------- lotes
  void _seedLotes() {
    if (lotes.isNotEmpty) return;
    lotes.add(
      Lote(
        id: _nextId('LOT'),
        fechaIngreso: '12/04/2026',
        horaIngreso: '08:30 AM',
        galpon: 'Galpón 1',
        pesoPromedio: '1.2 kg',
        semanasVida: 12,
        numAves: 5000,
        linea: 'Hy-Line Brown',
        responsable: 'David Ruano',
        certificados: true,
        informe: true,
      ),
    );
    lotes.add(
      Lote(
        id: _nextId('LOT'),
        fechaIngreso: '15/04/2026',
        horaIngreso: '09:00 AM',
        galpon: 'Galpón 2',
        pesoPromedio: '0.8 kg',
        semanasVida: 8,
        numAves: 4500,
        linea: 'Lohmann Brown',
        responsable: 'Maria Rojas',
        certificados: true,
        informe: false,
      ),
    );
  }

  void addLote(Lote l) {
    lotes.add(l);
    _pushNotification(
      tipo: 'Lotes',
      modulo: 'Lotes',
      titulo: 'Nuevo lote registrado: ${l.galpon}',
      detalle:
          '${Formatters.number(l.numAves)} aves (${l.linea}) asignadas a ${l.responsable}.',
      critica: false,
      route: AppRoutes.lotes,
      referenciaId: l.id,
    );
    _syncMutation((repo) => repo.createLote(l));
    notifyListeners();
  }

  void updateLote(Lote updated) {
    final index = lotes.indexWhere((l) => l.id == updated.id);
    if (index != -1) {
      lotes[index] = updated;
      _syncMutation((repo) => repo.updateLote(updated));
      notifyListeners();
    }
  }

  void removeLote(String id) {
    lotes.removeWhere((l) => l.id == id);
    _syncMutation((repo) => repo.deleteLote(id));
    notifyListeners();
  }

  String nextLoteId() => _nextId('LOT');

  List<String> get galpones {
    return const ['Galpón 1', 'Galpón 2'];
  }

  // ------------------------------------------------------------ produccion
  void _seedProduccion() {
    if (producciones.isNotEmpty) return;
    producciones.add(
      ProduccionDiaria(
        id: _nextId('PRD'),
        fecha: Formatters.today(),
        galpon: 'Galpón 1',
        lote: 'Lote 2026-A',
        linea: 'Hy-Line Brown',
        edadSemanas: 22,
        buenos: 1180,
        rotos: 40,
        descarte: 20,
        trabajador: 'David Ruano',
        alimentoKg: 110,
      ),
    );
  }

  void addProduccion(ProduccionDiaria p) {
    producciones.add(p);
    final highBreakage = p.total > 0 && (p.rotos / p.total) > 0.15;
    _pushNotification(
      tipo: 'Producción',
      modulo: 'Producción',
      titulo: highBreakage
          ? 'Ruptura elevada en ${p.galpon}'
          : 'Producción registrada: ${p.galpon}',
      detalle:
          '${Formatters.number(p.buenos)} buenos, ${p.rotos} rotos y ${p.descarte} descarte (${p.trabajador}).',
      critica: highBreakage,
      route: AppRoutes.produccion,
      referenciaId: p.id,
    );
    _syncMutation((repo) => repo.createProduccion(p));
    notifyListeners();
  }

  void updateProduccion(ProduccionDiaria updated) {
    final index = producciones.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      producciones[index] = updated;
      _syncMutation((repo) => repo.updateProduccion(updated));
      notifyListeners();
    }
  }

  void removeProduccion(String id) {
    producciones.removeWhere((p) => p.id == id);
    _syncMutation((repo) => repo.deleteProduccion(id));
    notifyListeners();
  }

  String nextProduccionId() => _nextId('PRD');

  int get huevosHoy => producciones.fold(0, (a, p) => a + p.buenos);

  int get recoleccionesHoy => producciones.length;

  double get alimentoConsumidoHoy =>
      producciones.fold<double>(0, (a, p) => a + p.alimentoKg) +
      alimentosSuministrados.fold<double>(
        0,
        (total, registro) => total + registro.cantidadKg,
      );

  void addAlimentoConsumido(double kg) {
    final item = RegistroAlimentoSuministrado(
      id: _nextId('ALI'),
      fecha: DateTime.now(),
      cantidadKg: kg,
    );
    alimentosSuministrados.insert(0, item);
    _syncMutation((repo) => repo.createAlimento(item));
    notifyListeners();
  }

  void updateAlimentoSuministrado(String id, double cantidadKg) {
    final index = alimentosSuministrados.indexWhere(
      (registro) => registro.id == id,
    );
    if (index == -1) return;
    alimentosSuministrados[index].cantidadKg = cantidadKg;
    final updated = alimentosSuministrados[index];
    _syncMutation((repo) => repo.updateAlimento(updated));
    notifyListeners();
  }

  void removeAlimentoSuministrado(String id) {
    alimentosSuministrados.removeWhere((registro) => registro.id == id);
    _syncMutation((repo) => repo.deleteAlimento(id));
    notifyListeners();
  }

  int get edadAvesActual => producciones.isEmpty
      ? 0
      : edadAvesActualParaGalpon(producciones.first.galpon);

  int edadAvesActualParaGalpon(String galpon) {
    for (final lote in lotes) {
      if (lote.galpon == galpon) return lote.semanasVida;
    }
    if (producciones.isEmpty) return 0;
    for (final produccion in producciones) {
      if (produccion.galpon == galpon) return produccion.edadSemanas;
    }
    return 0;
  }

  String? lineaGeneticaParaGalpon(String galpon) {
    for (final lote in lotes) {
      if (lote.galpon == galpon &&
          lote.linea.trim().isNotEmpty &&
          lote.linea.trim() != '--') {
        return lote.linea;
      }
    }
    for (final produccion in producciones) {
      if (produccion.galpon == galpon &&
          produccion.linea.trim().isNotEmpty &&
          produccion.linea.trim() != 'N/A') {
        return produccion.linea;
      }
    }
    return null;
  }

  String get galponMonitoreado =>
      producciones.isEmpty ? '--' : producciones.first.galpon;

  int get produccionEstimada => huevosHoy;

  double get puntajeCA {
    if (producciones.isEmpty) return 0;
    final total = producciones.fold(0, (a, p) => a + p.total);
    if (total == 0) return 0;
    return alimentoConsumidoHoy / (total / 12.0);
  }

  // -------------------------------------------------------- clasificaciones
  void _seedClasificacion() {
    // The reference shows an empty history by default.
  }

  bool addClasificacion(Clasificacion c) {
    if (c.produccionId != null && isProduccionClasificada(c.produccionId!)) {
      return false;
    }
    clasificaciones.insert(0, c);
    _pushNotification(
      tipo: 'Producción',
      modulo: 'Clasificación',
      titulo: 'Nueva clasificación registrada',
      detalle: '${c.galpon}: ${c.produccionHoy} huevos clasificados.',
      critica: false,
      route: AppRoutes.clasificacion,
      referenciaId: c.id,
    );
    _syncMutation((repo) => repo.createClasificacion(c));
    notifyListeners();
    return true;
  }

  bool isProduccionClasificada(String produccionId) => clasificaciones.any(
    (clasificacion) => clasificacion.produccionId == produccionId,
  );

  void updateClasificacion(Clasificacion updated) {
    final index = clasificaciones.indexWhere((c) => c.id == updated.id);
    if (index == -1) return;
    clasificaciones[index] = updated;

    for (final transaccion in transacciones) {
      if (transaccion.clasificacionId != updated.id) continue;
      transaccion
        ..fecha = updated.fecha
        ..galpon = updated.galpon
        ..concepto = 'Venta de huevos'
        ..monto = updated.totalDinero.toDouble()
        ..hora = updated.hora
        ..cantidad = updated.totalPanales.toDouble()
        ..precioUnitario = updated.totalPanales == 0
            ? 0
            : updated.totalDinero.toDouble() / updated.totalPanales;
      _syncMutation((repo) => repo.updateTransaccion(transaccion));
    }
    _syncMutation((repo) => repo.updateClasificacion(updated));
    notifyListeners();
  }

  void removeClasificacion(String id) {
    clasificaciones.removeWhere((c) => c.id == id);
    _syncMutation((repo) => repo.deleteClasificacion(id));
    notifyListeners();
  }

  String nextClasificacionId() => _nextId('CLA');

  // ------------------------------------------------------------ mortalidad
  void _seedMortalidad() {}

  void addMortalidad(Mortalidad m) {
    mortalidades.insert(0, m);
    final isCritical = m.cantidad >= 20;
    _pushNotification(
      tipo: 'Mortalidad',
      modulo: 'Mortalidad',
      titulo: isCritical
          ? 'Alta Mortalidad: ${m.galpon}'
          : 'Mortalidad registrada: ${m.galpon}',
      detalle: 'Se registraron ${m.cantidad} bajas (${m.causa}).',
      critica: isCritical,
      route: AppRoutes.mortalidad,
      referenciaId: m.id,
    );
    _syncMortalidadGasto(m);
    _syncMutation((repo) => repo.createMortalidad(m));
    notifyListeners();
  }

  void _syncMortalidadGasto(Mortalidad m) {
    final tx = TransaccionFinanciera(
      id: _nextId('FIN'),
      fecha: m.fecha,
      galpon: m.galpon,
      concepto: 'Manejo de mortalidad (${m.cantidad} aves)',
      categoria: CategoriaFinanciera.salud,
      monto: m.cantidad * 1500,
      estado: 'Pendiente',
      hora: m.hora,
    );
    transacciones.insert(0, tx);
    _syncMutation((repo) => repo.createTransaccion(tx));
  }

  void removeMortalidad(String id) {
    mortalidades.removeWhere((m) => m.id == id);
    _syncMutation((repo) => repo.deleteMortalidad(id));
    notifyListeners();
  }

  String nextMortalidadId() => _nextId('MOR');

  int get mortalidadTotalMes => mortalidades.fold(0, (a, m) => a + m.cantidad);

  String get causaPrincipalMortalidad {
    if (mortalidades.isEmpty) return '--';
    final counts = <String, int>{};
    for (final m in mortalidades) {
      counts[m.causa] = (counts[m.causa] ?? 0) + m.cantidad;
    }
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return top.key;
  }

  double get tasaMortalidad {
    final aves = lotes.fold(0, (a, l) => a + l.numAves);
    if (aves == 0) return 0;
    return (mortalidadTotalMes / aves) * 100;
  }

  // ------------------------------------------------------------- morbilidad
  void _seedMorbilidad() {}

  void addMorbilidad(Morbilidad m) {
    morbilidades.insert(0, m);
    _pushNotification(
      tipo: 'Morbilidad',
      modulo: 'Morbilidad',
      titulo: 'Nuevo caso de morbilidad en ${m.lote}',
      detalle: m.sintomas,
      critica: m.afectacion.toLowerCase().contains('alta'),
      route: AppRoutes.morbilidad,
      referenciaId: m.id,
    );
    _syncMutation((repo) => repo.createMorbilidad(m));
    notifyListeners();
  }

  void removeMorbilidad(String id) {
    morbilidades.removeWhere((m) => m.id == id);
    _syncMutation((repo) => repo.deleteMorbilidad(id));
    notifyListeners();
  }

  String nextMorbilidadId() => _nextId('MRB');

  // ------------------------------------------------------------ tratamiento
  void _seedTratamientos() {}

  void addTratamiento(Tratamiento t) {
    tratamientos.insert(0, t);
    _pushNotification(
      tipo: 'Tratamiento',
      modulo: 'Tratamiento',
      titulo: 'Tratamiento ${t.estado.toLowerCase()}: ${t.medicamento}',
      detalle:
          '${t.ubicacion} · Vía ${t.via} · Responsable: ${t.responsable}.',
      critica: t.estado.toLowerCase() == 'suspendido',
      route: AppRoutes.tratamiento,
      referenciaId: t.id,
    );
    _syncMutation((repo) => repo.createTratamiento(t));
    notifyListeners();
  }

  void removeTratamiento(String id) {
    tratamientos.removeWhere((t) => t.id == id);
    _syncMutation((repo) => repo.deleteTratamiento(id));
    notifyListeners();
  }

  String nextTratamientoId() => _nextId('TRT');

  // ---------------------------------------------------------------- finanzas
  void _seedFinanzas() {}

  void addTransaccion(TransaccionFinanciera t, {bool notify = true}) {
    transacciones.insert(0, t);
    if (notify) {
      final isHighExpense = !t.isIngreso && t.monto >= 500000;
      _pushNotification(
        tipo: 'Finanzas',
        modulo: 'Finanzas',
        titulo: t.isIngreso
            ? 'Ingreso registrado: ${t.concepto}'
            : 'Gasto registrado: ${t.concepto}',
        detalle:
            '${t.galpon} · ${Formatters.currency(t.monto)} (${t.categoria.label}).',
        critica: isHighExpense,
        route: AppRoutes.finanzas,
        referenciaId: t.id,
      );
    }
    _syncMutation((repo) => repo.createTransaccion(t));
    notifyListeners();
  }

  void updateTransaccion(TransaccionFinanciera updated) {
    final index = transacciones.indexWhere((t) => t.id == updated.id);
    if (index == -1) return;
    final transaccion = transacciones[index];
    transaccion
      ..fecha = updated.fecha
      ..galpon = updated.galpon
      ..concepto = updated.concepto
      ..categoria = updated.categoria
      ..monto = updated.monto
      ..estado = updated.estado
      ..hora = updated.hora
      ..cantidad = updated.cantidad
      ..precioUnitario = updated.precioUnitario;
    _syncMutation((repo) => repo.updateTransaccion(transaccion));
    notifyListeners();
  }

  TransaccionFinanciera transferClasificacionToFinanzas(Clasificacion c) {
    for (final transaccion in transacciones) {
      if (transaccion.clasificacionId == c.id) return transaccion;
    }

    final transaccion = TransaccionFinanciera(
      id: _nextId('FIN'),
      fecha: c.fecha,
      galpon: c.galpon,
      concepto: 'Venta de huevos',
      categoria: CategoriaFinanciera.ventaHuevos,
      monto: c.totalDinero.toDouble(),
      estado: 'Completado',
      hora: c.hora,
      clasificacionId: c.id,
      cantidad: c.totalPanales.toDouble(),
      precioUnitario: c.totalPanales == 0
          ? 0
          : c.totalDinero.toDouble() / c.totalPanales,
    );
    addTransaccion(transaccion);
    return transaccion;
  }

  void removeTransaccion(String id) {
    transacciones.removeWhere((t) => t.id == id);
    _syncMutation((repo) => repo.deleteTransaccion(id));
    notifyListeners();
  }

  String nextTransaccionId() => _nextId('FIN');

  double get ingresosVentas =>
      transacciones.where((t) => t.isIngreso).fold(0, (a, t) => a + t.monto);

  double get gastosOperativos =>
      transacciones.where((t) => !t.isIngreso).fold(0, (a, t) => a + t.monto);

  double get utilidadNeta => ingresosVentas - gastosOperativos;

  double get viabilidad {
    if (ingresosVentas == 0) return 0;
    final ratio = utilidadNeta / ingresosVentas;
    return (ratio * 100).clamp(-100, 100);
  }

  /// Poultry sold per type key (from classifications).
  Map<String, int> get panalesVendidos {
    final map = {for (final k in Clasificacion.tipoKeys) k: 0};
    for (final c in clasificaciones) {
      c.tipos.forEach((k, v) => map[k] = (map[k] ?? 0) + v);
    }
    return map;
  }

  Map<CategoriaFinanciera, double> get gastoPorCategoria {
    final map = <CategoriaFinanciera, double>{};
    for (final t in transacciones.where((t) => !t.isIngreso)) {
      map[t.categoria] = (map[t.categoria] ?? 0) + t.monto;
    }
    return map;
  }

  // --------------------------------------------------------- notificaciones
  void _pushNotification({
    required String tipo,
    required String titulo,
    required String detalle,
    required bool critica,
    String? modulo,
    String? route,
    String? referenciaId,
  }) {
    final notification = AppNotification(
      id: _nextId('NTF'),
      tipo: tipo,
      modulo: modulo ?? tipo,
      titulo: titulo,
      detalle: detalle,
      fecha: 'Hace un momento',
      critica: critica,
      route: route,
      referenciaId: referenciaId,
      createdAt: DateTime.now(),
    );
    notificaciones.insert(0, notification);
    _syncMutation((repo) => repo.createNotificacion(notification));
  }

  void _seedNotificaciones() {
    if (notificaciones.isNotEmpty) return;
    final now = DateTime.now();
    notificaciones.addAll([
      AppNotification(
        id: _nextId('NTF'),
        tipo: 'Mortalidad',
        modulo: 'Mortalidad',
        titulo: 'Alta Mortalidad: Galpón 2',
        detalle: 'El índice ha superado el umbral del 2%.',
        fecha: 'Hace 5 min',
        critica: true,
        route: AppRoutes.mortalidad,
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      AppNotification(
        id: _nextId('NTF'),
        tipo: 'Producción',
        modulo: 'Producción',
        titulo: 'Producción: Incremento del 5%',
        detalle: 'Recolección optimizada en Galpón 1.',
        fecha: 'Hace 12 min',
        critica: false,
        route: AppRoutes.produccion,
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      AppNotification(
        id: _nextId('NTF'),
        tipo: 'Inventario',
        modulo: 'Inventario',
        titulo: 'Silo A: Nivel Bajo (15%)',
        detalle: 'Se requiere pedido de reposición inmediato en Galpón 1.',
        fecha: 'Hace 1 hora',
        critica: true,
        route: AppRoutes.produccion,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      AppNotification(
        id: _nextId('NTF'),
        tipo: 'Ambiente',
        modulo: 'Ambiente',
        titulo: 'Temp Crítica: Galpón 2 (32°C)',
        detalle: 'Extractores activados automáticamente.',
        fecha: 'Hace 5 horas',
        critica: false,
        route: AppRoutes.lotes,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ]);
  }

  void markNotificationRead(String id) {
    final index = notificaciones.indexWhere((n) => n.id == id);
    if (index == -1) return;
    notificaciones[index].leida = true;
    _syncMutation((repo) => repo.setNotificacionLeida(id, true));
    notifyListeners();
  }

  void toggleNotificationRead(String id) {
    final index = notificaciones.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final nextRead = !notificaciones[index].leida;
    notificaciones[index].leida = nextRead;
    _syncMutation((repo) => repo.setNotificacionLeida(id, nextRead));
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in notificaciones) {
      n.leida = true;
    }
    _syncMutation((repo) => repo.markAllNotificacionesLeidas());
    notifyListeners();
  }

  void removeNotificacion(String id) {
    notificaciones.removeWhere((n) => n.id == id);
    _syncMutation((repo) => repo.deleteNotificacion(id));
    notifyListeners();
  }

  int clearReadNotifications() {
    final readIds = notificaciones
        .where((n) => n.leida)
        .map((n) => n.id)
        .toList();
    if (readIds.isEmpty) return 0;
    notificaciones.removeWhere((n) => n.leida);
    for (final id in readIds) {
      _syncMutation((repo) => repo.deleteNotificacion(id));
    }
    notifyListeners();
    return readIds.length;
  }

  int get unreadNotifications => notificaciones.where((n) => !n.leida).length;
  int get criticalNotifications =>
      notificaciones.where((n) => n.critica).length;
  int get readNotifications => notificaciones.where((n) => n.leida).length;

  // ------------------------------------------------------- dashboard metrics
  int get usuariosActivos => users.where((u) => u.active).length;
  int get usuariosInhabilitados => users.where((u) => !u.active).length;

  int get reportesSemanales =>
      producciones.length +
      clasificaciones.length +
      mortalidades.length +
      morbilidades.length;

  int get alertasAlimento =>
      notificaciones.where((n) => n.tipo == 'Inventario').length;

  int get saludSistema {
    final base = 100 - criticalNotifications * 2;
    return base.clamp(0, 100);
  }
}
