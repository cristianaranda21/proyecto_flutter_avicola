import '../data/models.dart';
import 'api_client.dart';
import 'api_config.dart';

/// Instantánea completa de datos sincronizados desde la base de datos en Render.
class AvicolaSnapshot {
  const AvicolaSnapshot({
    this.users = const [],
    this.lotes = const [],
    this.producciones = const [],
    this.alimentos = const [],
    this.clasificaciones = const [],
    this.mortalidades = const [],
    this.morbilidades = const [],
    this.tratamientos = const [],
    this.transacciones = const [],
    this.notificaciones = const [],
  });

  final List<StaffUser> users;
  final List<Lote> lotes;
  final List<ProduccionDiaria> producciones;
  final List<RegistroAlimentoSuministrado> alimentos;
  final List<Clasificacion> clasificaciones;
  final List<Mortalidad> mortalidades;
  final List<Morbilidad> morbilidades;
  final List<Tratamiento> tratamientos;
  final List<TransaccionFinanciera> transacciones;
  final List<AppNotification> notificaciones;
}

/// Contrato de repositorio para desacoplar la UI/AppState del origen de datos
/// (modo local demo o backend Django + PostgreSQL en Render).
abstract class AvicolaRepository {
  Future<bool> checkHealth();
  Future<AppUserSession> login(String identifier, String password);
  Future<void> logout();

  Future<AvicolaSnapshot> fetchAllData();

  Future<List<StaffUser>> fetchUsers();
  Future<StaffUser> createUser(StaffUser user);
  Future<StaffUser> updateUser(StaffUser user);
  Future<void> deleteUser(String id);

  Future<List<Lote>> fetchLotes();
  Future<Lote> createLote(Lote lote);
  Future<Lote> updateLote(Lote lote);
  Future<void> deleteLote(String id);

  Future<List<ProduccionDiaria>> fetchProducciones();
  Future<ProduccionDiaria> createProduccion(ProduccionDiaria item);
  Future<ProduccionDiaria> updateProduccion(ProduccionDiaria item);
  Future<void> deleteProduccion(String id);

  Future<List<RegistroAlimentoSuministrado>> fetchAlimentos();
  Future<RegistroAlimentoSuministrado> createAlimento(
    RegistroAlimentoSuministrado item,
  );
  Future<RegistroAlimentoSuministrado> updateAlimento(
    RegistroAlimentoSuministrado item,
  );
  Future<void> deleteAlimento(String id);

  Future<List<Clasificacion>> fetchClasificaciones();
  Future<Clasificacion> createClasificacion(Clasificacion item);
  Future<Clasificacion> updateClasificacion(Clasificacion item);
  Future<void> deleteClasificacion(String id);

  Future<List<Mortalidad>> fetchMortalidades();
  Future<Mortalidad> createMortalidad(Mortalidad item);
  Future<void> deleteMortalidad(String id);

  Future<List<Morbilidad>> fetchMorbilidades();
  Future<Morbilidad> createMorbilidad(Morbilidad item);
  Future<void> deleteMorbilidad(String id);

  Future<List<Tratamiento>> fetchTratamientos();
  Future<Tratamiento> createTratamiento(Tratamiento item);
  Future<void> deleteTratamiento(String id);

  Future<List<TransaccionFinanciera>> fetchTransacciones();
  Future<TransaccionFinanciera> createTransaccion(TransaccionFinanciera item);
  Future<TransaccionFinanciera> updateTransaccion(TransaccionFinanciera item);
  Future<void> deleteTransaccion(String id);

  Future<List<AppNotification>> fetchNotificaciones();
  Future<AppNotification> createNotificacion(AppNotification item);
  Future<void> setNotificacionLeida(String id, bool leida);
  Future<void> markAllNotificacionesLeidas();
  Future<void> deleteNotificacion(String id);
}

/// Implementación HTTP REST para conectarse al backend desplegado en Render.
class RemoteAvicolaRepository implements AvicolaRepository {
  RemoteAvicolaRepository(this.client);

  final ApiClient client;

  String _itemPath(String collectionPath, String id) {
    final base = collectionPath.endsWith('/')
        ? collectionPath
        : '$collectionPath/';
    return '$base$id/';
  }

  @override
  Future<bool> checkHealth() async {
    await client.get(ApiConfig.healthEndpoint);
    return true;
  }

  @override
  Future<AppUserSession> login(String identifier, String password) async {
    final response = await client.post(
      ApiConfig.loginEndpoint,
      body: {
        'email': identifier,
        'username': identifier,
        'password': password,
      },
    );
    final session = AppUserSession.fromJson(response);
    client.setAuthToken(session.token);
    return session;
  }

  @override
  Future<void> logout() async {
    try {
      await client.post(ApiConfig.logoutEndpoint);
    } finally {
      client.setAuthToken(null);
    }
  }

  @override
  Future<AvicolaSnapshot> fetchAllData() async {
    final results = await Future.wait<dynamic>([
      fetchUsers(),
      fetchLotes(),
      fetchProducciones(),
      fetchAlimentos(),
      fetchClasificaciones(),
      fetchMortalidades(),
      fetchMorbilidades(),
      fetchTratamientos(),
      fetchTransacciones(),
      fetchNotificaciones(),
    ]);

    return AvicolaSnapshot(
      users: results[0] as List<StaffUser>,
      lotes: results[1] as List<Lote>,
      producciones: results[2] as List<ProduccionDiaria>,
      alimentos: results[3] as List<RegistroAlimentoSuministrado>,
      clasificaciones: results[4] as List<Clasificacion>,
      mortalidades: results[5] as List<Mortalidad>,
      morbilidades: results[6] as List<Morbilidad>,
      tratamientos: results[7] as List<Tratamiento>,
      transacciones: results[8] as List<TransaccionFinanciera>,
      notificaciones: results[9] as List<AppNotification>,
    );
  }

  @override
  Future<List<StaffUser>> fetchUsers() async {
    final list = await client.getList(ApiConfig.usersEndpoint);
    return list.map(StaffUser.fromJson).toList();
  }

  @override
  Future<StaffUser> createUser(StaffUser user) async {
    final json = await client.post(ApiConfig.usersEndpoint, body: user.toJson());
    return json.isEmpty ? user : StaffUser.fromJson(json);
  }

  @override
  Future<StaffUser> updateUser(StaffUser user) async {
    final json = await client.put(
      _itemPath(ApiConfig.usersEndpoint, user.id),
      body: user.toJson(),
    );
    return json.isEmpty ? user : StaffUser.fromJson(json);
  }

  @override
  Future<void> deleteUser(String id) =>
      client.delete(_itemPath(ApiConfig.usersEndpoint, id));

  @override
  Future<List<Lote>> fetchLotes() async {
    final list = await client.getList(ApiConfig.lotesEndpoint);
    return list.map(Lote.fromJson).toList();
  }

  @override
  Future<Lote> createLote(Lote lote) async {
    final json = await client.post(ApiConfig.lotesEndpoint, body: lote.toJson());
    return json.isEmpty ? lote : Lote.fromJson(json);
  }

  @override
  Future<Lote> updateLote(Lote lote) async {
    final json = await client.put(
      _itemPath(ApiConfig.lotesEndpoint, lote.id),
      body: lote.toJson(),
    );
    return json.isEmpty ? lote : Lote.fromJson(json);
  }

  @override
  Future<void> deleteLote(String id) =>
      client.delete(_itemPath(ApiConfig.lotesEndpoint, id));

  @override
  Future<List<ProduccionDiaria>> fetchProducciones() async {
    final list = await client.getList(ApiConfig.produccionEndpoint);
    return list.map(ProduccionDiaria.fromJson).toList();
  }

  @override
  Future<ProduccionDiaria> createProduccion(ProduccionDiaria item) async {
    final json = await client.post(
      ApiConfig.produccionEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : ProduccionDiaria.fromJson(json);
  }

  @override
  Future<ProduccionDiaria> updateProduccion(ProduccionDiaria item) async {
    final json = await client.put(
      _itemPath(ApiConfig.produccionEndpoint, item.id),
      body: item.toJson(),
    );
    return json.isEmpty ? item : ProduccionDiaria.fromJson(json);
  }

  @override
  Future<void> deleteProduccion(String id) =>
      client.delete(_itemPath(ApiConfig.produccionEndpoint, id));

  @override
  Future<List<RegistroAlimentoSuministrado>> fetchAlimentos() async {
    final list = await client.getList(ApiConfig.alimentosEndpoint);
    return list.map(RegistroAlimentoSuministrado.fromJson).toList();
  }

  @override
  Future<RegistroAlimentoSuministrado> createAlimento(
    RegistroAlimentoSuministrado item,
  ) async {
    final json = await client.post(
      ApiConfig.alimentosEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : RegistroAlimentoSuministrado.fromJson(json);
  }

  @override
  Future<RegistroAlimentoSuministrado> updateAlimento(
    RegistroAlimentoSuministrado item,
  ) async {
    final json = await client.put(
      _itemPath(ApiConfig.alimentosEndpoint, item.id),
      body: item.toJson(),
    );
    return json.isEmpty ? item : RegistroAlimentoSuministrado.fromJson(json);
  }

  @override
  Future<void> deleteAlimento(String id) =>
      client.delete(_itemPath(ApiConfig.alimentosEndpoint, id));

  @override
  Future<List<Clasificacion>> fetchClasificaciones() async {
    final list = await client.getList(ApiConfig.clasificacionEndpoint);
    return list.map(Clasificacion.fromJson).toList();
  }

  @override
  Future<Clasificacion> createClasificacion(Clasificacion item) async {
    final json = await client.post(
      ApiConfig.clasificacionEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : Clasificacion.fromJson(json);
  }

  @override
  Future<Clasificacion> updateClasificacion(Clasificacion item) async {
    final json = await client.put(
      _itemPath(ApiConfig.clasificacionEndpoint, item.id),
      body: item.toJson(),
    );
    return json.isEmpty ? item : Clasificacion.fromJson(json);
  }

  @override
  Future<void> deleteClasificacion(String id) =>
      client.delete(_itemPath(ApiConfig.clasificacionEndpoint, id));

  @override
  Future<List<Mortalidad>> fetchMortalidades() async {
    final list = await client.getList(ApiConfig.mortalidadEndpoint);
    return list.map(Mortalidad.fromJson).toList();
  }

  @override
  Future<Mortalidad> createMortalidad(Mortalidad item) async {
    final json = await client.post(
      ApiConfig.mortalidadEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : Mortalidad.fromJson(json);
  }

  @override
  Future<void> deleteMortalidad(String id) =>
      client.delete(_itemPath(ApiConfig.mortalidadEndpoint, id));

  @override
  Future<List<Morbilidad>> fetchMorbilidades() async {
    final list = await client.getList(ApiConfig.morbilidadEndpoint);
    return list.map(Morbilidad.fromJson).toList();
  }

  @override
  Future<Morbilidad> createMorbilidad(Morbilidad item) async {
    final json = await client.post(
      ApiConfig.morbilidadEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : Morbilidad.fromJson(json);
  }

  @override
  Future<void> deleteMorbilidad(String id) =>
      client.delete(_itemPath(ApiConfig.morbilidadEndpoint, id));

  @override
  Future<List<Tratamiento>> fetchTratamientos() async {
    final list = await client.getList(ApiConfig.tratamientosEndpoint);
    return list.map(Tratamiento.fromJson).toList();
  }

  @override
  Future<Tratamiento> createTratamiento(Tratamiento item) async {
    final json = await client.post(
      ApiConfig.tratamientosEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : Tratamiento.fromJson(json);
  }

  @override
  Future<void> deleteTratamiento(String id) =>
      client.delete(_itemPath(ApiConfig.tratamientosEndpoint, id));

  @override
  Future<List<TransaccionFinanciera>> fetchTransacciones() async {
    final list = await client.getList(ApiConfig.finanzasEndpoint);
    return list.map(TransaccionFinanciera.fromJson).toList();
  }

  @override
  Future<TransaccionFinanciera> createTransaccion(
    TransaccionFinanciera item,
  ) async {
    final json = await client.post(
      ApiConfig.finanzasEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : TransaccionFinanciera.fromJson(json);
  }

  @override
  Future<TransaccionFinanciera> updateTransaccion(
    TransaccionFinanciera item,
  ) async {
    final json = await client.put(
      _itemPath(ApiConfig.finanzasEndpoint, item.id),
      body: item.toJson(),
    );
    return json.isEmpty ? item : TransaccionFinanciera.fromJson(json);
  }

  @override
  Future<void> deleteTransaccion(String id) =>
      client.delete(_itemPath(ApiConfig.finanzasEndpoint, id));

  @override
  Future<List<AppNotification>> fetchNotificaciones() async {
    final list = await client.getList(ApiConfig.notificacionesEndpoint);
    return list.map(AppNotification.fromJson).toList();
  }

  @override
  Future<AppNotification> createNotificacion(AppNotification item) async {
    final json = await client.post(
      ApiConfig.notificacionesEndpoint,
      body: item.toJson(),
    );
    return json.isEmpty ? item : AppNotification.fromJson(json);
  }

  @override
  Future<void> setNotificacionLeida(String id, bool leida) async {
    await client.patch(
      _itemPath(ApiConfig.notificacionesEndpoint, id),
      body: {'leida': leida, 'is_read': leida},
    );
  }

  @override
  Future<void> markAllNotificacionesLeidas() async {
    await client.post(ApiConfig.notificacionesMarkAllEndpoint);
  }

  @override
  Future<void> deleteNotificacion(String id) =>
      client.delete(_itemPath(ApiConfig.notificacionesEndpoint, id));
}
