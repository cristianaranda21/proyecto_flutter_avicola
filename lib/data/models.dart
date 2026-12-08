import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Application roles. The reference app exposes three roles.
enum AppRole {
  admin('Instructor Líder', 'Instructor Líder (Admin)'),
  aprendiz('Aprendiz de Contrato', 'Aprendiz Sena'),
  investigador('Instructor Investigador', 'Instructor Investigador');

  const AppRole(this.label, this.displayName);
  final String label;
  final String displayName;

  static AppRole fromKey(String key) {
    final normalized = key.trim().toLowerCase();
    if (normalized.contains('aprendiz')) return AppRole.aprendiz;
    if (normalized.contains('investigador')) return AppRole.investigador;
    return AppRole.admin;
  }

  String get key => name;
}

class AppUserSession {
  const AppUserSession({
    required this.role,
    required this.name,
    required this.email,
    required this.avatarUrl,
    this.id,
    this.token,
    this.refreshToken,
  });

  final String? id;
  final AppRole role;
  final String name;
  final String email;
  final String avatarUrl;
  final String? token;
  final String? refreshToken;

  factory AppUserSession.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;
    final roleRaw =
        '${userMap['role'] ?? userMap['rol'] ?? json['role'] ?? 'admin'}';
    final role = AppRole.fromKey(roleRaw);
    final name =
        '${userMap['name'] ?? userMap['full_name'] ?? userMap['username'] ?? role.displayName}';
    final email = '${userMap['email'] ?? ''}';
    final avatar = '${userMap['avatar_url'] ?? userMap['avatarUrl'] ?? ''}';
    return AppUserSession(
      id: userMap['id']?.toString(),
      role: role,
      name: name,
      email: email,
      avatarUrl: avatar.isEmpty
          ? AppUserSession.forRole(role).avatarUrl
          : avatar,
      token: (json['access'] ?? json['token'] ?? json['access_token'])
          ?.toString(),
      refreshToken: (json['refresh'] ?? json['refresh_token'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'role': role.key,
    'name': name,
    'email': email,
    'avatarUrl': avatarUrl,
    if (token != null) 'token': token,
    if (refreshToken != null) 'refreshToken': refreshToken,
  };

  AppUserSession copyWith({
    String? id,
    AppRole? role,
    String? name,
    String? email,
    String? avatarUrl,
    String? token,
    String? refreshToken,
  }) {
    return AppUserSession(
      id: id ?? this.id,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }

  static AppUserSession forRole(AppRole role) {
    switch (role) {
      case AppRole.admin:
        return const AppUserSession(
          role: AppRole.admin,
          name: 'Instructor Líder (Admin)',
          email: 'admin.lider@granja.com',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Instructor+Lider&background=5be830&color=fff',
        );
      case AppRole.aprendiz:
        return const AppUserSession(
          role: AppRole.aprendiz,
          name: 'Aprendiz Sena',
          email: 'aprendiz.sena@granja.com',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Aprendiz+Sena&background=0284c7&color=fff',
        );
      case AppRole.investigador:
        return const AppUserSession(
          role: AppRole.investigador,
          name: 'Instructor Investigador',
          email: 'investigador.sena@granja.com',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Instructor+Investigador&background=f59e0b&color=fff',
        );
    }
  }
}

/// A staff member (Gestión de Usuarios).
class StaffUser {
  StaffUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.document,
    required this.role,
    required this.residence,
    required this.joinDate,
    this.joinTime = '',
    this.active = true,
  });

  final String id;
  String name;
  String email;
  String phone;
  String document;
  String role;
  String residence;
  String joinDate;
  String joinTime;
  bool active;

  factory StaffUser.fromJson(Map<String, dynamic> json) {
    return StaffUser(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? json['nombre'] ?? ''}',
      email: '${json['email'] ?? json['correo'] ?? ''}',
      phone: '${json['phone'] ?? json['telefono'] ?? ''}',
      document: '${json['document'] ?? json['documento'] ?? ''}',
      role: '${json['role'] ?? json['rol'] ?? ''}',
      residence: '${json['residence'] ?? json['residencia'] ?? ''}',
      joinDate:
          '${json['joinDate'] ?? json['join_date'] ?? json['fecha_ingreso'] ?? ''}',
      joinTime:
          '${json['joinTime'] ?? json['join_time'] ?? json['hora_ingreso'] ?? ''}',
      active: _parseBool(json['active'] ?? json['is_active'] ?? true),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'document': document,
    'role': role,
    'residence': residence,
    'join_date': joinDate,
    'join_time': joinTime,
    'active': active,
  };
}

/// A galpón / lote (Administrar lotes).
class Lote {
  Lote({
    required this.id,
    required this.fechaIngreso,
    required this.horaIngreso,
    required this.galpon,
    required this.pesoPromedio,
    required this.semanasVida,
    required this.numAves,
    required this.linea,
    required this.responsable,
    this.certificados = false,
    this.certificadoNombre,
    this.certificadoContenido,
    this.informe = false,
  });

  final String id;
  String fechaIngreso;
  String horaIngreso;
  String galpon;
  String pesoPromedio;
  int semanasVida;
  int numAves;
  String linea;
  String responsable;
  bool certificados;
  String? certificadoNombre;
  Uint8List? certificadoContenido;
  bool informe;

  factory Lote.fromJson(Map<String, dynamic> json) {
    final certBase64 =
        json['certificadoContenido'] ?? json['certificado_contenido'];
    Uint8List? bytes;
    if (certBase64 is String && certBase64.isNotEmpty) {
      try {
        bytes = base64Decode(certBase64);
      } on FormatException {
        bytes = null;
      }
    }
    return Lote(
      id: '${json['id'] ?? ''}',
      fechaIngreso:
          '${json['fechaIngreso'] ?? json['fecha_ingreso'] ?? ''}',
      horaIngreso: '${json['horaIngreso'] ?? json['hora_ingreso'] ?? ''}',
      galpon: '${json['galpon'] ?? ''}',
      pesoPromedio:
          '${json['pesoPromedio'] ?? json['peso_promedio'] ?? ''}',
      semanasVida: _parseInt(json['semanasVida'] ?? json['semanas_vida']),
      numAves: _parseInt(json['numAves'] ?? json['num_aves']),
      linea: '${json['linea'] ?? json['linea_genetica'] ?? ''}',
      responsable: '${json['responsable'] ?? ''}',
      certificados: _parseBool(json['certificados'] ?? false),
      certificadoNombre:
          (json['certificadoNombre'] ?? json['certificado_nombre'])
              ?.toString(),
      certificadoContenido: bytes,
      informe: _parseBool(json['informe'] ?? false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha_ingreso': fechaIngreso,
    'hora_ingreso': horaIngreso,
    'galpon': galpon,
    'peso_promedio': pesoPromedio,
    'semanas_vida': semanasVida,
    'num_aves': numAves,
    'linea': linea,
    'responsable': responsable,
    'certificados': certificados,
    if (certificadoNombre != null) 'certificado_nombre': certificadoNombre,
    if (certificadoContenido != null)
      'certificado_contenido': base64Encode(certificadoContenido!),
    'informe': informe,
  };

  static int edadAproximadaDesdePeso(int pesoGramos, String linea) {
    final normalizedLine = linea.toLowerCase();
    final curve = switch (normalizedLine) {
      'isa brown' => const [
        (0, 40),
        (2, 125),
        (4, 285),
        (6, 455),
        (8, 660),
        (10, 850),
        (12, 1030),
        (14, 1180),
        (16, 1300),
        (18, 1400),
        (20, 1500),
        (22, 1600),
        (24, 1680),
      ],
      'lohmann brown' => const [
        (0, 40),
        (2, 125),
        (4, 290),
        (6, 460),
        (8, 670),
        (10, 870),
        (12, 1050),
        (14, 1200),
        (16, 1320),
        (18, 1420),
        (20, 1520),
        (22, 1620),
        (24, 1700),
      ],
      'babcock' => const [
        (0, 40),
        (2, 120),
        (4, 280),
        (6, 450),
        (8, 650),
        (10, 840),
        (12, 1020),
        (14, 1170),
        (16, 1290),
        (18, 1390),
        (20, 1490),
        (22, 1590),
        (24, 1670),
      ],
      'dekalb' => const [
        (0, 40),
        (2, 120),
        (4, 280),
        (6, 450),
        (8, 655),
        (10, 845),
        (12, 1030),
        (14, 1185),
        (16, 1305),
        (18, 1410),
        (20, 1510),
        (22, 1610),
        (24, 1690),
      ],
      _ => const [
        (0, 40),
        (2, 120),
        (4, 280),
        (6, 450),
        (8, 650),
        (10, 840),
        (12, 1020),
        (14, 1170),
        (16, 1290),
        (18, 1390),
        (20, 1490),
        (22, 1590),
        (24, 1670),
      ],
    };

    if (pesoGramos <= curve.first.$2) return curve.first.$1;
    for (var i = 1; i < curve.length; i++) {
      final (week, upperWeight) = curve[i];
      final (previousWeek, lowerWeight) = curve[i - 1];
      if (pesoGramos <= upperWeight) {
        final portion =
            (pesoGramos - lowerWeight) / (upperWeight - lowerWeight);
        return (previousWeek + (week - previousWeek) * portion).round();
      }
    }
    return curve.last.$1;
  }
}

/// Daily production record (Producción Diaria).
class ProduccionDiaria {
  ProduccionDiaria({
    required this.id,
    required this.fecha,
    required this.galpon,
    required this.lote,
    required this.linea,
    required this.edadSemanas,
    required this.buenos,
    required this.rotos,
    required this.descarte,
    required this.trabajador,
    this.hora = '',
    this.alimentoKg = 0,
  });

  final String id;
  String fecha;
  String galpon;
  String lote;
  String linea;
  int edadSemanas;
  int buenos;
  int rotos;
  int descarte;
  String trabajador;
  String hora;
  double alimentoKg;

  int get total => buenos + rotos + descarte;

  factory ProduccionDiaria.fromJson(Map<String, dynamic> json) {
    return ProduccionDiaria(
      id: '${json['id'] ?? ''}',
      fecha: '${json['fecha'] ?? ''}',
      galpon: '${json['galpon'] ?? ''}',
      lote: '${json['lote'] ?? ''}',
      linea: '${json['linea'] ?? json['linea_genetica'] ?? ''}',
      edadSemanas: _parseInt(json['edadSemanas'] ?? json['edad_semanas']),
      buenos: _parseInt(json['buenos']),
      rotos: _parseInt(json['rotos']),
      descarte: _parseInt(json['descarte']),
      trabajador: '${json['trabajador'] ?? json['responsable'] ?? ''}',
      hora: '${json['hora'] ?? ''}',
      alimentoKg: _parseDouble(json['alimentoKg'] ?? json['alimento_kg']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha': fecha,
    'galpon': galpon,
    'lote': lote,
    'linea': linea,
    'edad_semanas': edadSemanas,
    'buenos': buenos,
    'rotos': rotos,
    'descarte': descarte,
    'trabajador': trabajador,
    'hora': hora,
    'alimento_kg': alimentoKg,
  };
}

/// Record of feed supplied outside a daily production entry.
class RegistroAlimentoSuministrado {
  RegistroAlimentoSuministrado({
    required this.id,
    required this.fecha,
    required this.cantidadKg,
  });

  final String id;
  final DateTime fecha;
  double cantidadKg;

  factory RegistroAlimentoSuministrado.fromJson(Map<String, dynamic> json) {
    return RegistroAlimentoSuministrado(
      id: '${json['id'] ?? ''}',
      fecha:
          DateTime.tryParse('${json['fecha'] ?? ''}') ?? DateTime.now(),
      cantidadKg: _parseDouble(json['cantidadKg'] ?? json['cantidad_kg']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha': fecha.toIso8601String(),
    'cantidad_kg': cantidadKg,
  };
}

/// Egg classification (Clasificación Huevos).
class Clasificacion {
  Clasificacion({
    required this.id,
    required this.fecha,
    required this.galpon,
    required this.tipos,
    required this.sobrantesSiguiente,
    required this.responsable,
    required this.observaciones,
    this.hora = '',
    this.produccionId,
  });

  final String id;
  String fecha;
  String galpon;

  /// Count per egg type key: C, B, A, AA, AAA, Jumbo.
  Map<String, int> tipos;
  int sobrantesSiguiente;
  String responsable;
  String observaciones;
  String hora;
  final String? produccionId;

  static const List<String> tipoKeys = ['C', 'B', 'A', 'AA', 'AAA', 'Jumbo'];
  static const Map<String, double> precios = {
    'C': 10500,
    'B': 12000,
    'A': 13500,
    'AA': 15000,
    'AAA': 16500,
    'Jumbo': 18000,
  };

  int get produccionHoy => tipos.values.fold(0, (a, b) => a + b);

  int get totalPanales =>
      tipos.values.fold(0, (total, cantidad) => total + cantidad ~/ 30);

  int get totalDinero {
    var total = 0.0;
    for (final entry in tipos.entries) {
      total += (precios[entry.key] ?? 0) * (entry.value ~/ 30);
    }
    return total.round();
  }

  factory Clasificacion.fromJson(Map<String, dynamic> json) {
    final rawTipos = json['tipos'];
    final parsedTipos = <String, int>{};
    if (rawTipos is Map) {
      rawTipos.forEach((key, value) {
        parsedTipos['$key'] = _parseInt(value);
      });
    } else {
      for (final k in tipoKeys) {
        final keyLower = 'tipo_${k.toLowerCase()}';
        if (json.containsKey(k) || json.containsKey(keyLower)) {
          parsedTipos[k] = _parseInt(json[k] ?? json[keyLower]);
        }
      }
    }

    return Clasificacion(
      id: '${json['id'] ?? ''}',
      fecha: '${json['fecha'] ?? ''}',
      galpon: '${json['galpon'] ?? ''}',
      tipos: parsedTipos,
      sobrantesSiguiente: _parseInt(
        json['sobrantesSiguiente'] ?? json['sobrantes_siguiente'],
      ),
      responsable: '${json['responsable'] ?? ''}',
      observaciones: '${json['observaciones'] ?? ''}',
      hora: '${json['hora'] ?? ''}',
      produccionId: (json['produccionId'] ?? json['produccion_id'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha': fecha,
    'galpon': galpon,
    'tipos': tipos,
    'sobrantes_siguiente': sobrantesSiguiente,
    'responsable': responsable,
    'observaciones': observaciones,
    'hora': hora,
    if (produccionId != null) 'produccion_id': produccionId,
  };
}

/// Avian mortality record (Mortalidad).
class Mortalidad {
  Mortalidad({
    required this.id,
    required this.fecha,
    required this.galpon,
    required this.cantidad,
    required this.edadSemanas,
    required this.causa,
    required this.necropsia,
    required this.disposicion,
    this.hora = '',
  });

  final String id;
  String fecha;
  String galpon;
  int cantidad;
  int edadSemanas;
  String causa;
  String necropsia;
  String disposicion;
  String hora;

  factory Mortalidad.fromJson(Map<String, dynamic> json) {
    return Mortalidad(
      id: '${json['id'] ?? ''}',
      fecha: '${json['fecha'] ?? ''}',
      galpon: '${json['galpon'] ?? ''}',
      cantidad: _parseInt(json['cantidad']),
      edadSemanas: _parseInt(json['edadSemanas'] ?? json['edad_semanas']),
      causa: '${json['causa'] ?? ''}',
      necropsia: '${json['necropsia'] ?? ''}',
      disposicion: '${json['disposicion'] ?? ''}',
      hora: '${json['hora'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha': fecha,
    'galpon': galpon,
    'cantidad': cantidad,
    'edad_semanas': edadSemanas,
    'causa': causa,
    'necropsia': necropsia,
    'disposicion': disposicion,
    'hora': hora,
  };
}

/// Morbidity record (Morbilidad).
class Morbilidad {
  Morbilidad({
    required this.id,
    required this.fecha,
    required this.lote,
    required this.sintomas,
    required this.afectacion,
    required this.accion,
    required this.responsable,
    required this.tratamiento,
    this.hora = '',
  });

  final String id;
  String fecha;
  String lote;
  String sintomas;
  String afectacion;
  String accion;
  String responsable;
  String tratamiento;
  String hora;

  factory Morbilidad.fromJson(Map<String, dynamic> json) {
    return Morbilidad(
      id: '${json['id'] ?? ''}',
      fecha: '${json['fecha'] ?? ''}',
      lote: '${json['lote'] ?? json['galpon'] ?? ''}',
      sintomas: '${json['sintomas'] ?? ''}',
      afectacion: '${json['afectacion'] ?? ''}',
      accion: '${json['accion'] ?? ''}',
      responsable: '${json['responsable'] ?? ''}',
      tratamiento: '${json['tratamiento'] ?? ''}',
      hora: '${json['hora'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha': fecha,
    'lote': lote,
    'sintomas': sintomas,
    'afectacion': afectacion,
    'accion': accion,
    'responsable': responsable,
    'tratamiento': tratamiento,
    'hora': hora,
  };
}

/// Treatment record (Tratamiento).
class Tratamiento {
  Tratamiento({
    required this.id,
    required this.medicamento,
    required this.tipo,
    required this.ubicacion,
    required this.via,
    required this.inicio,
    required this.duracion,
    required this.diagnostico,
    required this.responsable,
    required this.estado,
    this.hora = '',
  });

  final String id;
  String medicamento;
  String tipo;
  String ubicacion;
  String via;
  String inicio;
  String duracion;
  String diagnostico;
  String responsable;
  String estado;
  String hora;

  factory Tratamiento.fromJson(Map<String, dynamic> json) {
    return Tratamiento(
      id: '${json['id'] ?? ''}',
      medicamento: '${json['medicamento'] ?? ''}',
      tipo: '${json['tipo'] ?? ''}',
      ubicacion: '${json['ubicacion'] ?? json['galpon'] ?? ''}',
      via: '${json['via'] ?? ''}',
      inicio: '${json['inicio'] ?? json['fecha_inicio'] ?? ''}',
      duracion: '${json['duracion'] ?? ''}',
      diagnostico: '${json['diagnostico'] ?? ''}',
      responsable: '${json['responsable'] ?? ''}',
      estado: '${json['estado'] ?? ''}',
      hora: '${json['hora'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'medicamento': medicamento,
    'tipo': tipo,
    'ubicacion': ubicacion,
    'via': via,
    'inicio': inicio,
    'duracion': duracion,
    'diagnostico': diagnostico,
    'responsable': responsable,
    'estado': estado,
    'hora': hora,
  };
}

enum CategoriaFinanciera {
  ventaHuevos('Venta de Huevos', true),
  alimentos('Alimentos', false),
  salud('Salud y Vacunas', false),
  infraestructura('Infraestructura', false);

  const CategoriaFinanciera(this.label, this.isIngreso);
  final String label;
  final bool isIngreso;

  static CategoriaFinanciera fromKey(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final cat in values) {
      if (cat.name.toLowerCase() == normalized ||
          cat.label.toLowerCase() == normalized) {
        return cat;
      }
    }
    if (normalized.contains('venta') || normalized.contains('huevo')) {
      return CategoriaFinanciera.ventaHuevos;
    }
    if (normalized.contains('alimento')) return CategoriaFinanciera.alimentos;
    if (normalized.contains('salud') || normalized.contains('vacuna')) {
      return CategoriaFinanciera.salud;
    }
    return CategoriaFinanciera.infraestructura;
  }
}

/// Financial movement (Finanzas).
class TransaccionFinanciera {
  TransaccionFinanciera({
    required this.id,
    required this.fecha,
    required this.galpon,
    required this.concepto,
    required this.categoria,
    required this.monto,
    required this.estado,
    this.hora = '',
    this.clasificacionId,
    this.cantidad = 0,
    this.precioUnitario = 0,
  });

  final String id;
  String fecha;
  String galpon;
  String concepto;
  CategoriaFinanciera categoria;
  double monto;
  String estado;
  String hora;
  final String? clasificacionId;
  double cantidad;
  double precioUnitario;

  bool get isIngreso => categoria.isIngreso;

  factory TransaccionFinanciera.fromJson(Map<String, dynamic> json) {
    return TransaccionFinanciera(
      id: '${json['id'] ?? ''}',
      fecha: '${json['fecha'] ?? ''}',
      galpon: '${json['galpon'] ?? 'Ninguno'}',
      concepto: '${json['concepto'] ?? ''}',
      categoria: CategoriaFinanciera.fromKey(
        '${json['categoria'] ?? 'infraestructura'}',
      ),
      monto: _parseDouble(json['monto']),
      estado: '${json['estado'] ?? 'Completado'}',
      hora: '${json['hora'] ?? ''}',
      clasificacionId:
          (json['clasificacionId'] ?? json['clasificacion_id'])?.toString(),
      cantidad: _parseDouble(json['cantidad']),
      precioUnitario: _parseDouble(
        json['precioUnitario'] ?? json['precio_unitario'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha': fecha,
    'galpon': galpon,
    'concepto': concepto,
    'categoria': categoria.name,
    'monto': monto,
    'estado': estado,
    'hora': hora,
    if (clasificacionId != null) 'clasificacion_id': clasificacionId,
    'cantidad': cantidad,
    'precio_unitario': precioUnitario,
  };
}

/// Notification (Centro de Notificaciones).
class AppNotification {
  AppNotification({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.detalle,
    required this.fecha,
    required this.critica,
    this.leida = false,
    this.modulo,
    this.route,
    this.referenciaId,
    this.createdAt,
  });

  final String id;
  String tipo;
  String titulo;
  String detalle;
  String fecha;
  bool critica;
  bool leida;
  String? modulo;
  String? route;
  String? referenciaId;
  DateTime? createdAt;

  String get effectiveModule => (modulo != null && modulo!.trim().isNotEmpty)
      ? modulo!
      : tipo;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final createdRaw = json['createdAt'] ?? json['created_at'];
    return AppNotification(
      id: '${json['id'] ?? ''}',
      tipo: '${json['tipo'] ?? json['type'] ?? 'Sistema'}',
      titulo: '${json['titulo'] ?? json['title'] ?? ''}',
      detalle: '${json['detalle'] ?? json['message'] ?? json['detail'] ?? ''}',
      fecha: '${json['fecha'] ?? json['timestamp_label'] ?? 'Reciente'}',
      critica: _parseBool(json['critica'] ?? json['is_critical'] ?? false),
      leida: _parseBool(json['leida'] ?? json['is_read'] ?? false),
      modulo: (json['modulo'] ?? json['module'])?.toString(),
      route: json['route']?.toString(),
      referenciaId:
          (json['referenciaId'] ?? json['referencia_id'])?.toString(),
      createdAt: createdRaw == null ? null : DateTime.tryParse('$createdRaw'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tipo': tipo,
    'titulo': titulo,
    'detalle': detalle,
    'fecha': fecha,
    'critica': critica,
    'leida': leida,
    if (modulo != null) 'modulo': modulo,
    if (route != null) 'route': route,
    if (referenciaId != null) 'referencia_id': referenciaId,
    if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
  };

  AppNotification copyWith({
    String? tipo,
    String? titulo,
    String? detalle,
    String? fecha,
    bool? critica,
    bool? leida,
    String? modulo,
    String? route,
    String? referenciaId,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id,
      tipo: tipo ?? this.tipo,
      titulo: titulo ?? this.titulo,
      detalle: detalle ?? this.detalle,
      fecha: fecha ?? this.fecha,
      critica: critica ?? this.critica,
      leida: leida ?? this.leida,
      modulo: modulo ?? this.modulo,
      route: route ?? this.route,
      referenciaId: referenciaId ?? this.referenciaId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// A single report data row produced by the report generator.
class ReportRow {
  const ReportRow({
    required this.fecha,
    required this.galpon,
    required this.cantidad,
  });
  final String fecha;
  final String galpon;
  final int cantidad;
}

/// Reusable formatting helpers.
class Formatters {
  Formatters._();

  static String currency(num value) {
    final digits = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return '\$${buffer.toString()}';
  }

  static String number(num value) {
    final digits = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String today() {
    return date(DateTime.now());
  }

  static String date(DateTime value) {
    return '${_two(value.day)}/${_two(value.month)}/${value.year}';
  }

  static String nowTime() {
    final now = DateTime.now();
    return '${_two(now.hour)}:${_two(now.minute)}';
  }

  static String _two(int v) => v < 10 ? '0$v' : '$v';
}

/// Common egg-type colors used across classification / finances.
const Map<String, Color> kEggTypeColors = {
  'C': Color(0xFF94A3B8),
  'B': Color(0xFF0EA5E9),
  'A': Color(0xFF22C55E),
  'AA': Color(0xFFF59E0B),
  'AAA': Color(0xFF8B5CF6),
  'Jumbo': Color(0xFFEF4444),
};

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse('$value') ?? 0;
}

double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

bool _parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = '$value'.trim().toLowerCase();
  return text == 'true' || text == '1' || text == 'si' || text == 'yes';
}
