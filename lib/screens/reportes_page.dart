import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/app_state.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

class ReportesPage extends StatefulWidget {
  const ReportesPage({super.key});

  @override
  State<ReportesPage> createState() => _ReportesPageState();
}

class _ReportesPageState extends State<ReportesPage> {
  static const String _tipoProduccion = 'Producción de huevos';
  static const String _tipoClasificacion = 'Clasificación de huevos';
  static const String _tipoMortalidad = 'Mortalidad de aves';
  static const String _tipoMorbilidad = 'Morbilidad de aves';

  String _tipo = _tipoProduccion;
  String _galpon = 'Todos los galpones';
  DateTime? _inicio;
  DateTime? _fin;
  List<_ReportRow> _rows = const [];

  AppState get _state => AppState.instance;

  List<String> get _galponOptions => ['Todos los galpones', ..._state.galpones];

  Future<void> _pickDate(bool start) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (start) {
          _inicio = picked;
        } else {
          _fin = picked;
        }
      });
    }
  }

  void _setDateRange(String range) {
    final today = DateTime.now();
    final endOfToday = DateTime(today.year, today.month, today.day);
    DateTime start;
    DateTime end = endOfToday;
    switch (range) {
      case 'today':
        start = endOfToday;
      case '7days':
        start = endOfToday.subtract(const Duration(days: 6));
      case 'thisMonth':
        start = DateTime(today.year, today.month);
      case 'lastMonth':
        start = DateTime(today.year, today.month - 1);
        end = DateTime(today.year, today.month, 0);
      case 'thisYear':
        start = DateTime(today.year);
      default:
        return;
    }
    setState(() {
      _inicio = start;
      _fin = end;
    });
  }

  void _resetFilters() {
    setState(() {
      _tipo = _tipoProduccion;
      _galpon = 'Todos los galpones';
      _inicio = null;
      _fin = null;
      _rows = const [];
    });
  }

  DateTime? _parse(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  bool _inRange(String fecha) {
    if (_inicio == null && _fin == null) return true;
    final d = _parse(fecha);
    if (d == null) return true;
    if (_inicio != null &&
        d.isBefore(DateTime(_inicio!.year, _inicio!.month, _inicio!.day))) {
      return false;
    }
    if (_fin != null &&
        d.isAfter(DateTime(_fin!.year, _fin!.month, _fin!.day))) {
      return false;
    }
    return true;
  }

  void _generar() {
    final rows = <_ReportRow>[];
    bool matchGalpon(String g) =>
        _galpon == 'Todos los galpones' || g == _galpon;

    switch (_tipo) {
      case _tipoProduccion:
        for (final p in _state.producciones) {
          if (matchGalpon(p.galpon) && _inRange(p.fecha)) {
            rows.add(
              _ReportRow(
                fecha: p.fecha,
                galpon: p.galpon,
                cantidad: p.total,
                detalles: {
                  'Buenos': Formatters.number(p.buenos),
                  'Rotos': Formatters.number(p.rotos),
                  'Descarte': Formatters.number(p.descarte),
                  'Total': Formatters.number(p.total),
                  'Jornada': p.hora.isEmpty ? 'N/A' : p.hora,
                  'Responsable': p.trabajador.isEmpty ? 'N/A' : p.trabajador,
                },
                metricas: {
                  'buenos': p.buenos,
                  'rotos': p.rotos,
                  'descarte': p.descarte,
                },
              ),
            );
          }
        }
        break;
      case _tipoClasificacion:
        for (final c in _state.clasificaciones) {
          if (matchGalpon(c.galpon) && _inRange(c.fecha)) {
            rows.add(
              _ReportRow(
                fecha: c.fecha,
                galpon: c.galpon,
                cantidad: c.produccionHoy,
                detalles: {
                  'Código': c.id,
                  'Categorías': c.tipos.entries
                      .where((entry) => entry.value > 0)
                      .map((entry) => '${entry.key}: ${entry.value}')
                      .join(', '),
                  'Panales': Formatters.number(c.totalPanales),
                  'Sobrantes': Formatters.number(c.sobrantesSiguiente),
                  'Valor': Formatters.currency(c.totalDinero),
                  'Responsable': c.responsable.isEmpty ? 'N/A' : c.responsable,
                },
                metricas: {
                  'panales': c.totalPanales,
                  'sobrantes': c.sobrantesSiguiente,
                  'valor': c.totalDinero,
                  for (final entry in c.tipos.entries)
                    'tipo_${entry.key}': entry.value,
                },
              ),
            );
          }
        }
        break;
      case _tipoMortalidad:
        for (final m in _state.mortalidades) {
          if (matchGalpon(m.galpon) && _inRange(m.fecha)) {
            rows.add(
              _ReportRow(
                fecha: m.fecha,
                galpon: m.galpon,
                cantidad: m.cantidad,
                detalles: {
                  'Aves': Formatters.number(m.cantidad),
                  'Edad': '${m.edadSemanas}',
                  'Causa': m.causa.isEmpty ? 'N/A' : m.causa,
                  'Necropsia': m.necropsia.isEmpty ? 'N/A' : m.necropsia,
                  'Disposición': m.disposicion.isEmpty ? 'N/A' : m.disposicion,
                },
                categoria: m.causa,
              ),
            );
          }
        }
        break;
      case _tipoMorbilidad:
        for (final m in _state.morbilidades) {
          if ((_galpon == 'Todos los galpones' || m.lote == _galpon) &&
              _inRange(m.fecha)) {
            rows.add(
              _ReportRow(
                fecha: m.fecha,
                galpon: m.lote,
                cantidad: 1,
                detalles: {
                  'Incidencias': '1',
                  'Síntomas': m.sintomas.isEmpty ? 'N/A' : m.sintomas,
                  'Gravedad': m.afectacion.isEmpty ? 'N/A' : m.afectacion,
                  'Acción': m.accion.isEmpty ? 'N/A' : m.accion,
                  'Responsable': m.responsable.isEmpty ? 'N/A' : m.responsable,
                },
                categoria: m.sintomas,
                nivel: m.afectacion,
              ),
            );
          }
        }
        break;
    }
    setState(() {
      _rows = rows;
    });
  }

  Future<void> _exportPdf() async {
    final document = pw.Document();
    final columns = _detailColumns;
    final metrics = _summaryMetrics;
    final chartRows = _rows.take(12).toList();
    final maxAmount = chartRows.isEmpty
        ? 1
        : chartRows.map((row) => row.cantidad).reduce((a, b) => a > b ? a : b);
    final green = PdfColor.fromHex('#49E619');
    final greenDark = PdfColor.fromHex('#195A0F');
    final slate = PdfColor.fromHex('#0F172A');
    final muted = PdfColor.fromHex('#505050');
    final light = PdfColor.fromHex('#F6F8F6');
    final generatedAt = DateTime.now();
    final generatedLabel =
        '${Formatters.date(generatedAt)} ${TimeOfDay.fromDateTime(generatedAt).format(context)}';
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.fromLTRB(32, 34, 32, 42),
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: pw.BoxDecoration(
            color: green,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'AVISENA COL',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: slate,
                    ),
                  ),
                  pw.Text(
                    'Sistema Integral de Gestión y Trazabilidad Avícola',
                    style: pw.TextStyle(fontSize: 7, color: slate),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    '${'Informe:'.tr} ${_tipo.tr}',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: slate,
                    ),
                  ),
                  pw.Text(
                    '${'Generado:'.tr} $generatedLabel',
                    style: pw.TextStyle(fontSize: 7, color: slate),
                  ),
                ],
              ),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: green, width: 1.2)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'AVISENA COL - SENA Centro Agropecuario y de Biotecnología',
                style: pw.TextStyle(fontSize: 7, color: muted),
              ),
              pw.Text(
                '${'Página'.tr} ${context.pageNumber} ${'de'.tr} ${context.pagesCount}',
                style: pw.TextStyle(fontSize: 7, color: muted),
              ),
            ],
          ),
        ),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.Text(
            '${'Reporte Consolidado:'.tr} ${_tipo.tr}',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: slate,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Resumen ejecutivo y detalle de operaciones según los criterios de consulta.'
                .tr,
            style: pw.TextStyle(fontSize: 8, color: muted),
          ),
          pw.SizedBox(height: 12),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: light,
              border: pw.Border(
                left: pw.BorderSide(color: greenDark, width: 3),
              ),
            ),
            child: pw.Wrap(
              spacing: 22,
              runSpacing: 8,
              children: [
                _pdfMetadata('Tipo de reporte'.tr, _tipo.tr),
                _pdfMetadata('Galpón'.tr, _galpon.tr),
                _pdfMetadata(
                  'Fecha de inicio'.tr,
                  _inicio == null
                      ? 'Todo el historial'.tr
                      : Formatters.date(_inicio!),
                ),
                _pdfMetadata(
                  'Fecha de fin'.tr,
                  _fin == null ? 'Hasta la fecha'.tr : Formatters.date(_fin!),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Resumen de indicadores clave'.tr,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: greenDark,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < metrics.length; i++) ...[
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: light,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(4),
                      ),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          metrics[i].$1.toUpperCase(),
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 6,
                            color: muted,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          metrics[i].$2,
                          textAlign: pw.TextAlign.center,
                          maxLines: 2,
                          style: pw.TextStyle(
                            fontSize: 8,
                            color: slate,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (i < metrics.length - 1) pw.SizedBox(width: 4),
              ],
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Tendencia de registros'.tr,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: greenDark,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Container(
            height: 92,
            padding: const pw.EdgeInsets.fromLTRB(8, 8, 8, 4),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                for (final row in chartRows)
                  pw.Expanded(
                    child: pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 2),
                      child: pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.end,
                        children: [
                          pw.Text(
                            Formatters.number(row.cantidad),
                            style: pw.TextStyle(fontSize: 6, color: muted),
                          ),
                          pw.SizedBox(height: 3),
                          pw.Container(
                            height: (54 * row.cantidad / maxAmount)
                                .clamp(3, 54)
                                .toDouble(),
                            decoration: pw.BoxDecoration(
                              color: green,
                              borderRadius: const pw.BorderRadius.vertical(
                                top: pw.Radius.circular(2),
                              ),
                            ),
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            row.fecha,
                            maxLines: 1,
                            style: pw.TextStyle(fontSize: 5, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Detalle consolidado de registros'.tr,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: greenDark,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.TableHelper.fromTextArray(
            headers: [
              'Fecha'.tr,
              'Galpón'.tr,
              _quantityColumnLabel.tr,
              ...columns.map((column) => column.tr),
            ],
            data: [
              for (final row in _rows)
                [
                  row.fecha,
                  row.galpon,
                  Formatters.number(row.cantidad),
                  for (final column in columns)
                    row.detalles[column] ?? Formatters.number(row.cantidad),
                ],
            ],
            headerDecoration: pw.BoxDecoration(color: green),
            headerStyle: pw.TextStyle(
              fontSize: 7,
              fontWeight: pw.FontWeight.bold,
              color: slate,
            ),
            cellStyle: const pw.TextStyle(fontSize: 6.5),
            cellAlignment: pw.Alignment.center,
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 3,
              vertical: 4,
            ),
            oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.4),
          ),
        ],
      ),
    );

    final bytes = await document.save();
    final fileName =
        'reporte-avicola-${_tipo.toLowerCase().replaceAll(' ', '-')}.pdf';
    final exported = kIsWeb
        ? await Printing.sharePdf(
            bytes: bytes,
            filename: fileName,
            subject: '${'Reporte de'.tr} ${_tipo.tr}',
          )
        : await Printing.layoutPdf(
            name: fileName,
            onLayout: (_) async => bytes,
          );
    if (!mounted) return;
    if (exported) {
      showAppSnackBar(
        context,
        kIsWeb
            ? 'Descarga del PDF iniciada.'
            : 'PDF listo para guardar o compartir.',
      );
    } else if (kIsWeb) {
      showAppSnackBar(context, 'No se pudo descargar el PDF.');
    }
  }

  int get _total => _rows.fold<int>(0, (a, r) => a + r.cantidad);
  double get _promedio => _rows.isEmpty ? 0 : _total / _rows.length;
  int get _max => _rows.isEmpty
      ? 0
      : _rows.map((r) => r.cantidad).reduce((a, b) => a > b ? a : b);
  int get _min => _rows.isEmpty
      ? 0
      : _rows.map((r) => r.cantidad).reduce((a, b) => a < b ? a : b);

  int _sumMetric(String key) =>
      _rows.fold<int>(0, (total, row) => total + (row.metricas[key] ?? 0));

  List<String> get _detailColumns => switch (_tipo) {
    _tipoProduccion => [
      'Buenos',
      'Rotos',
      'Descarte',
      'Jornada',
      'Responsable',
    ],
    _tipoClasificacion => [
      'Código',
      'Categorías',
      'Panales',
      'Sobrantes',
      'Valor',
      'Responsable',
    ],
    _tipoMortalidad => ['Edad', 'Causa', 'Necropsia', 'Disposición'],
    _ => ['Síntomas', 'Gravedad', 'Acción', 'Responsable'],
  };

  String get _quantityColumnLabel => switch (_tipo) {
    _tipoProduccion => 'Total huevos',
    _tipoClasificacion => 'Unidades',
    _tipoMortalidad => 'Aves bajas',
    _ => 'Incidencias',
  };

  List<(String, String, IconData)> get _summaryMetrics => switch (_tipo) {
    _tipoProduccion => [
      ('Total recolectado', Formatters.number(_total), Icons.egg_outlined),
      (
        'Huevos buenos',
        Formatters.number(_sumMetric('buenos')),
        Icons.check_circle_outline,
      ),
      (
        'Huevos rotos',
        Formatters.number(_sumMetric('rotos')),
        Icons.warning_amber_outlined,
      ),
      (
        'Descarte',
        Formatters.number(_sumMetric('descarte')),
        Icons.delete_outline,
      ),
      (
        'Tasa de merma',
        '${_total == 0 ? '0.0' : ((_sumMetric('rotos') + _sumMetric('descarte')) * 100 / _total).toStringAsFixed(1)}%',
        Icons.trending_down,
      ),
    ],
    _tipoClasificacion => [
      ('Total clasificado', Formatters.number(_total), Icons.egg_alt_outlined),
      (
        'Panales completos',
        Formatters.number(
          _rows.fold<int>(
            0,
            (sum, row) => sum + (row.metricas['panales'] ?? 0),
          ),
        ),
        Icons.grid_view_outlined,
      ),
      (
        'Sobrantes',
        Formatters.number(
          _rows.fold<int>(
            0,
            (sum, row) => sum + (row.metricas['sobrantes'] ?? 0),
          ),
        ),
        Icons.inventory_2_outlined,
      ),
      (
        'Valor estimado',
        Formatters.currency(
          _rows.fold<int>(0, (sum, row) => sum + (row.metricas['valor'] ?? 0)),
        ),
        Icons.attach_money,
      ),
    ],
    _tipoMortalidad => [
      (
        'Total de bajas',
        Formatters.number(_total),
        Icons.warning_amber_outlined,
      ),
      (
        'Promedio por registro',
        _promedio.toStringAsFixed(1),
        Icons.analytics_outlined,
      ),
      ('Pico máximo', Formatters.number(_max), Icons.trending_up),
      ('Pico mínimo', Formatters.number(_min), Icons.trending_down),
    ],
    _ => [
      (
        'Incidencias',
        Formatters.number(_rows.length),
        Icons.description_outlined,
      ),
      (
        'Gravedad principal',
        _leadingValue((row) => row.nivel),
        Icons.warning_amber_outlined,
      ),
      (
        'Síntoma principal',
        _leadingValue((row) => row.categoria),
        Icons.monitor_heart_outlined,
      ),
      (
        'Galpón más frecuente',
        _leadingValue((row) => row.galpon),
        Icons.home_work_outlined,
      ),
    ],
  };

  String _leadingValue(String? Function(_ReportRow) valueFor) {
    final counts = <String, int>{};
    for (final row in _rows) {
      final value = valueFor(row);
      if (value != null && value.isNotEmpty) {
        counts.update(value, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    if (counts.isEmpty) return 'Sin datos'.tr;
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  pw.Widget _pdfMetadata(String label, String value) => pw.RichText(
    text: pw.TextSpan(
      children: [
        pw.TextSpan(
          text: '$label: ',
          style: pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('#505050'),
          ),
        ),
        pw.TextSpan(
          text: value,
          style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('#0F172A')),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    _state.ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.reportes,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Generación de reportes'.tr,
              subtitle:
                  'Analiza y exporta métricas de producción, clasificación y sanidad avícola.'
                      .tr,
            ),
            const SizedBox(height: 24),
            _filtersCard(),
            const SizedBox(height: 16),
            _resumenCard(),
            const SizedBox(height: 16),
            _comportamientoCard(),
            const SizedBox(height: 24),
            _detalleCard(),
          ],
        ),
      ),
    );
  }

  Widget _filtersCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Filtros del reporte'.tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.restart_alt, size: 18),
                label: Text('Restablecer'.tr),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Selecciona los criterios para generar el reporte.'.tr,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Rápido:'.tr,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final range in [
                ('Hoy', 'today'),
                ('Últimos 7 días', '7days'),
                ('Este mes', 'thisMonth'),
                ('Mes anterior', 'lastMonth'),
                ('Este año', 'thisYear'),
              ])
                ActionChip(
                  label: Text(range.$1.tr),
                  onPressed: () => _setDateRange(range.$2),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final fields = <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel('Tipo de reporte'.tr),
                    DropdownButtonFormField<String>(
                      initialValue: _tipo,
                      isExpanded: true,
                      items: [
                        DropdownMenuItem(
                          value: _tipoProduccion,
                          child: Text(_tipoProduccion.tr),
                        ),
                        DropdownMenuItem(
                          value: _tipoClasificacion,
                          child: Text(_tipoClasificacion.tr),
                        ),
                        DropdownMenuItem(
                          value: _tipoMortalidad,
                          child: Text(_tipoMortalidad.tr),
                        ),
                        DropdownMenuItem(
                          value: _tipoMorbilidad,
                          child: Text(_tipoMorbilidad.tr),
                        ),
                      ],
                      onChanged: (v) => setState(() => _tipo = v ?? _tipo),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel('Galpón'.tr),
                    DropdownButtonFormField<String>(
                      initialValue: _galpon,
                      isExpanded: true,
                      items: [
                        for (final g in _galponOptions)
                          DropdownMenuItem(
                            value: g,
                            child: Text(g == 'Todos los galpones' ? g.tr : g),
                          ),
                      ],
                      onChanged: (v) => setState(() => _galpon = v ?? _galpon),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel('Fecha de inicio'.tr),
                    _dateField(_inicio, () => _pickDate(true)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel('Fecha de fin'.tr),
                    _dateField(_fin, () => _pickDate(false)),
                  ],
                ),
              ];
              if (constraints.maxWidth < 780) {
                return Column(
                  children: [
                    for (final f in fields) ...[f, const SizedBox(height: 14)],
                    _reportActionButtons(fullWidth: true),
                  ],
                );
              }
              if (constraints.maxWidth < 1100) {
                return Column(
                  children: [
                    for (var i = 0; i < fields.length; i += 2) ...[
                      Row(
                        children: [
                          Expanded(child: fields[i]),
                          const SizedBox(width: 16),
                          Expanded(child: fields[i + 1]),
                        ],
                      ),
                      if (i < fields.length - 2) const SizedBox(height: 14),
                    ],
                    const SizedBox(height: 20),
                    _reportActionButtons(fullWidth: false),
                  ],
                );
              }
              return Column(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < fields.length; i++) ...[
                        Expanded(child: fields[i]),
                        if (i < fields.length - 1) const SizedBox(width: 16),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  _reportActionButtons(fullWidth: false),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _reportActionButtons({required bool fullWidth}) {
    final generateButton = ElevatedButton.icon(
      onPressed: _generar,
      icon: const Icon(Icons.assessment_outlined, size: 18),
      label: Text('Generar reporte'.tr),
    );
    final downloadButton = FilledButton.icon(
      onPressed: _rows.isEmpty ? null : _exportPdf,
      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
      label: Text('Descargar PDF'.tr),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.danger,
        foregroundColor: Colors.white,
      ),
    );

    if (fullWidth) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          generateButton,
          if (_rows.isNotEmpty) ...[const SizedBox(height: 8), downloadButton],
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        generateButton,
        if (_rows.isNotEmpty) ...[const SizedBox(width: 10), downloadButton],
      ],
    );
  }

  Widget _dateField(DateTime? value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.calendar_month_outlined, size: 18),
        ),
        child: Text(
          value == null ? 'dd/mm/aaaa' : Formatters.date(value),
          style: TextStyle(color: value == null ? AppColors.textMuted : null),
        ),
      ),
    );
  }

  Widget _resumenCard() {
    final cards = _summaryMetrics;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen del reporte'.tr,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Indicadores clave consolidados a partir de los filtros seleccionados.'
                .tr,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;
              final crossAxisCount = constraints.maxWidth < 380 ? 1 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: crossAxisCount == 1
                      ? 2.4
                      : isWide
                      ? 2.1
                      : 1.4,
                ),
                itemCount: cards.length,
                itemBuilder: (context, index) {
                  final c = cards[index];
                  return StatCard(label: c.$1.tr, value: c.$2, icon: c.$3);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _comportamientoCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trend = SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tendencia en el tiempo'.tr,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              if (_rows.isEmpty)
                SizedBox(
                  height: 160,
                  child: Center(
                    child: Text(
                      'No hay datos suficientes para generar el gráfico.'.tr,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                SizedBox(height: 180, child: _SimpleBarChart(rows: _rows)),
            ],
          ),
        );
        final distribution = _distributionCard();
        if (constraints.maxWidth < 850) {
          return Column(
            children: [trend, const SizedBox(height: 16), distribution],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: trend),
            const SizedBox(width: 16),
            Expanded(child: distribution),
          ],
        );
      },
    );
  }

  Widget _distributionCard() {
    final values = <String, int>{};
    if (_tipo == _tipoProduccion) {
      values.addAll({
        'Buenos'.tr: _sumMetric('buenos'),
        'Rotos'.tr: _sumMetric('rotos'),
        'Descarte'.tr: _sumMetric('descarte'),
      });
    } else if (_tipo == _tipoClasificacion) {
      for (final key in ['C', 'B', 'A', 'AA', 'AAA', 'Jumbo']) {
        final total = _sumMetric('tipo_$key');
        if (total > 0) values[key] = total;
      }
    } else {
      for (final row in _rows) {
        if (row.categoria.isNotEmpty) {
          values.update(
            row.categoria,
            (count) => count + row.cantidad,
            ifAbsent: () => row.cantidad,
          );
        }
      }
    }
    final maxValue = values.values.fold<int>(
      0,
      (max, value) => value > max ? value : max,
    );
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tipo == _tipoProduccion || _tipo == _tipoClasificacion
                ? 'Distribución por categoría'.tr
                : 'Principales causas'.tr,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 16),
          if (values.isEmpty)
            SizedBox(
              height: 160,
              child: Center(
                child: Text(
                  'No hay datos suficientes para generar el gráfico.'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            for (final entry in values.entries) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    Formatters.number(entry.value),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: maxValue == 0 ? 0 : entry.value / maxValue,
                  minHeight: 8,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _detalleCard() {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detalleHeader(),
          const Divider(height: 1),
          if (_rows.isEmpty)
            EmptyState(
              icon: Icons.table_chart_outlined,
              message: 'No hay datos para mostrar.'.tr,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 600) {
                  return Column(
                    children: [
                      for (var i = 0; i < _rows.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _reportRowCard(_rows[i]),
                      ],
                    ],
                  );
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text('FECHA'.tr)),
                      DataColumn(label: Text('GALPÓN'.tr)),
                      DataColumn(label: Text(_quantityColumnLabel.tr)),
                      for (final column in _detailColumns)
                        DataColumn(label: Text(column.tr)),
                    ],
                    rows: [
                      for (final r in _rows)
                        DataRow(
                          cells: [
                            DataCell(Text(r.fecha)),
                            DataCell(Text(r.galpon)),
                            DataCell(Text(Formatters.number(r.cantidad))),
                            for (final column in _detailColumns)
                              DataCell(
                                Text(
                                  r.detalles[column] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _detalleHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detalle consolidado de registros'.tr,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 2),
          Text(
            '${_rows.length} ${'registros encontrados'.tr}',
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _reportRowCard(_ReportRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.table_rows_outlined,
                color: AppColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.galpon,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      row.fecha,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.number(row.cantidad),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    _quantityColumnLabel.tr,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (row.detalles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in row.detalles.entries)
                  Container(
                    constraints: const BoxConstraints(maxWidth: 260),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entry.key}: ${entry.value}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SimpleBarChart extends StatelessWidget {
  const _SimpleBarChart({required this.rows});

  final List<_ReportRow> rows;

  @override
  Widget build(BuildContext context) {
    final max = rows.map((r) => r.cantidad).reduce((a, b) => a > b ? a : b);
    final data = rows.take(12).toList();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final r in data)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${r.cantidad}', style: const TextStyle(fontSize: 10)),
                  const SizedBox(height: 4),
                  Container(
                    height: max == 0
                        ? 4
                        : (120 * (r.cantidad / max)).clamp(4, 120),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r.fecha.length >= 5 ? r.fecha.substring(0, 5) : r.fecha,
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ReportRow {
  const _ReportRow({
    required this.fecha,
    required this.galpon,
    required this.cantidad,
    this.detalles = const {},
    this.metricas = const {},
    this.categoria = '',
    this.nivel = '',
  });

  final String fecha;
  final String galpon;
  final int cantidad;
  final Map<String, String> detalles;
  final Map<String, int> metricas;
  final String categoria;
  final String nivel;
}
