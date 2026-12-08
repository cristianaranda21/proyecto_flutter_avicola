import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_avicola/data/app_state.dart';
import 'package:app_avicola/data/models.dart';
import 'package:app_avicola/routes.dart';
import 'package:app_avicola/services/api_client.dart';
import 'package:app_avicola/services/api_config.dart';
import 'package:app_avicola/services/avicola_repository.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.loadSettings();
    AppState.instance.resetSettings();
  });

  test('models support snake_case and camelCase JSON serialization', () {
    final lote = Lote.fromJson({
      'id': 'LOT-10',
      'fecha_ingreso': '08/12/2026',
      'hora_ingreso': '07:30',
      'galpon': 'Galpón 1',
      'peso_promedio': '1.4 kg',
      'semanas_vida': 18,
      'num_aves': 4800,
      'linea_genetica': 'Hy-Line Brown',
      'responsable': 'David Ruano',
      'certificados': true,
      'informe': false,
    });
    expect(lote.id, 'LOT-10');
    expect(lote.semanasVida, 18);
    expect(lote.numAves, 4800);
    expect(lote.toJson()['num_aves'], 4800);

    final notification = AppNotification.fromJson({
      'id': 'NTF-99',
      'tipo': 'Mortalidad',
      'modulo': 'Mortalidad',
      'title': 'Alerta de prueba',
      'message': 'Detalle remoto',
      'timestamp_label': 'Hace 2 min',
      'is_critical': true,
      'is_read': false,
      'route': AppRoutes.mortalidad,
    });
    expect(notification.titulo, 'Alerta de prueba');
    expect(notification.critica, isTrue);
    expect(notification.leida, isFalse);
    expect(notification.route, AppRoutes.mortalidad);
    expect(notification.toJson()['modulo'], 'Mortalidad');
  });

  test('RemoteAvicolaRepository syncs data into AppState from Render API mock', () async {
    const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};
    final mockClient = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/health/')) {
        return http.Response(
          jsonEncode({'status': 'ok'}),
          200,
          headers: jsonHeaders,
        );
      }
      if (path.endsWith('/auth/login/')) {
        return http.Response(
          jsonEncode({
            'access': 'jwt-render-token',
            'user': {
              'id': '1',
              'role': 'admin',
              'name': 'Admin Render',
              'email': 'admin@render.com',
            },
          }),
          200,
          headers: jsonHeaders,
        );
      }
      if (path.endsWith('/users/')) {
        return http.Response(
          jsonEncode({
            'results': [
              {
                'id': 'USR-R1',
                'name': 'Usuario Render',
                'email': 'render@sena.edu.co',
                'phone': '3001112233',
                'document': '101010',
                'role': 'Instructor lider',
                'residence': 'Pasto',
                'join_date': '08/12/2026',
                'active': true,
              },
            ],
          }),
          200,
          headers: jsonHeaders,
        );
      }
      if (path.endsWith('/notificaciones/')) {
        return http.Response(
          jsonEncode([
            {
              'id': 'NTF-R1',
              'tipo': 'Producción',
              'modulo': 'Producción',
              'titulo': 'Sincronizado desde Render',
              'detalle': 'Registro guardado en PostgreSQL.',
              'fecha': 'Hace 1 min',
              'critica': false,
              'leida': false,
              'route': AppRoutes.produccion,
            },
          ]),
          200,
          headers: jsonHeaders,
        );
      }
      return http.Response(jsonEncode([]), 200, headers: jsonHeaders);
    });

    final config = const ApiConfig(
      baseUrl: 'https://avicola-api.onrender.com/api',
      useRemoteApi: true,
    );
    final apiClient = ApiClient(config: config, httpClient: mockClient);
    final repository = RemoteAvicolaRepository(apiClient);

    final state = AppState.instance;
    await state.configureRemoteApi(
      baseUrl: config.baseUrl,
      enabled: true,
      customRepository: repository,
      persist: false,
    );

    expect(state.isRemoteConnected, isTrue);
    expect(await state.testRemoteConnection(), isTrue);

    final loggedIn = await state.loginWithRemote('admin@render.com', '12345');
    expect(loggedIn, isTrue);
    expect(state.session?.name, 'Admin Render');
    expect(apiClient.authToken, 'jwt-render-token');
    expect(state.users.single.name, 'Usuario Render');
    expect(state.notificaciones.single.titulo, 'Sincronizado desde Render');
  });
}
