import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

class LotesPage extends StatefulWidget {
  const LotesPage({super.key});

  @override
  State<LotesPage> createState() => _LotesPageState();
}

class _LotesPageState extends State<LotesPage> {
  static const _pageSize = 10;

  final _searchController = TextEditingController();
  int _page = 0;

  // Listas de opciones para los menús desplegables
  static const List<String> _galponesOptions = ['Galpón 1', 'Galpón 2'];

  static const List<String> _lineasOptions = [
    'Hy-line brown',
    'isa brown',
    'Lohmann brown',
    'Babcock',
    'Dekalb',
  ];

  AppState get _state => AppState.instance;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Lote> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _state.lotes;
    return _state.lotes
        .where(
          (l) =>
              l.galpon.toLowerCase().contains(q) ||
              l.linea.toLowerCase().contains(q) ||
              l.responsable.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    _state.ensureSeeded();

    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final lotes = _filtered;
        final pageCount = lotes.isEmpty
            ? 1
            : (lotes.length - 1) ~/ _pageSize + 1;
        final firstRow = _page * _pageSize;
        final visibleLotes = lotes.skip(firstRow).take(_pageSize).toList();
        final isWide = MediaQuery.sizeOf(context).width >= 720;

        return AppShell(
          currentRoute: AppRoutes.lotes,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Registro de Galpones'.tr,
                subtitle: 'Control y seguimiento de lotes.'.tr,
                action: LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    width: constraints.maxWidth < 460 ? double.infinity : null,
                    child: ElevatedButton.icon(
                      onPressed: _showAddLoteDialog,
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Agregar nuevo galpón'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: isWide
                          ? Row(
                              children: [
                                const Text(
                                  'Historial de Galpones',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                const Spacer(),
                                SizedBox(width: 240, child: _searchField()),
                                const SizedBox(width: 12),
                                _exportButton(),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Historial de Galpones',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _searchField(),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: _exportButton(),
                                ),
                              ],
                            ),
                    ),
                    const Divider(height: 1),
                    if (lotes.isEmpty)
                      const EmptyState(
                        icon: Icons.inventory_2_outlined,
                        message: 'No se encontraron registros de Galpones.',
                      )
                    else if (!isWide)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            for (final lote in visibleLotes) _loteCard(lote),
                          ],
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('FECHA INGRESO')),
                            DataColumn(label: Text('HORA')),
                            DataColumn(label: Text('GALPÓN')),
                            DataColumn(label: Text('PESO PROM.')),
                            DataColumn(label: Text('SEMANA')),
                            DataColumn(label: Text('Nº AVES')),
                            DataColumn(label: Text('LÍNEA')),
                            DataColumn(label: Text('RESPONSABLE')),
                            DataColumn(label: Text('CERT.')),
                            DataColumn(label: Text('INFORME')),
                            DataColumn(label: Text('ACCIONES')),
                          ],
                          rows: visibleLotes.map(_buildRow).toList(),
                        ),
                      ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: _page > 0
                                ? () => setState(() => _page--)
                                : null,
                            child: const Text('Anterior'),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${_page + 1} / $pageCount',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _page + 1 < pageCount
                                ? () => setState(() => _page++)
                                : null,
                            child: const Text('Siguiente'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _searchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() => _page = 0),
      decoration: const InputDecoration(
        hintText: 'Buscar galpón...',
        prefixIcon: Icon(Icons.search, size: 18),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _responsiveFields(BuildContext context, List<Widget> fields) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 520
            ? 1
            : constraints.maxWidth < 840
            ? 2
            : 3;
        final gap = 12.0;
        final fieldWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 14,
          children: [
            for (final field in fields)
              SizedBox(width: fieldWidth, child: field),
          ],
        );
      },
    );
  }

  Widget _labeledField(String label, Widget child, {bool required = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: required),
        child,
      ],
    );
  }

  int? _pesoIngresadoEnGramos(String value) {
    final normalized = value.trim().toLowerCase().replaceAll(',', '.');
    final isKilograms = normalized.contains('kg');
    final number = normalized.replaceAll(RegExp(r'[^0-9.]'), '');
    final parsed = double.tryParse(number);
    if (parsed == null || parsed <= 0) return null;
    return (isKilograms ? parsed * 1000 : parsed).round();
  }

  int? _semanaIngresada(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed <= 0) return null;
    return parsed.round();
  }

  Widget _loteCard(Lote lote) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    lote.galpon,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  '${Formatters.number(lote.numAves)} aves',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${lote.linea} • ${lote.semanasVida} sem.'),
            Text(
              '${lote.fechaIngreso} · ${lote.responsable}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _statusChip(
                  lote.certificadoNombre == null
                      ? 'Certificado'
                      : 'Certificado adjunto',
                  lote.certificados,
                  AppColors.success,
                ),
                _statusChip('Informe', lote.informe, AppColors.info),
              ],
            ),
            if (lote.certificadoNombre != null) ...[
              const SizedBox(height: 4),
              Text(
                lote.certificadoNombre!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: [
                IconButton(
                  tooltip: 'Ver detalles'.tr,
                  icon: const Icon(
                    Icons.visibility_outlined,
                    color: AppColors.info,
                  ),
                  onPressed: () => _showViewLoteDialog(lote),
                ),
                IconButton(
                  tooltip: 'Editar'.tr,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.success,
                  ),
                  onPressed: () => _showEditLoteDialog(lote),
                ),
                IconButton(
                  tooltip: 'Eliminar'.tr,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.danger,
                  ),
                  onPressed: () => _deleteLote(lote),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, bool enabled, Color color) {
    return StatusChip(
      label: '$label: ${enabled ? 'Sí' : 'No'}',
      color: enabled ? color : AppColors.textMuted,
    );
  }

  Widget _exportButton() {
    return OutlinedButton.icon(
      onPressed: _exportCsv,
      icon: const Icon(Icons.file_download_outlined, size: 18),
      label: const Text('Exportar'),
    );
  }

  Future<void> _exportCsv() async {
    String csvValue(String value) => '"${value.replaceAll('"', '""')}"';

    final rows = [
      [
        'Fecha de ingreso',
        'Hora',
        'Galpón',
        'Peso promedio',
        'Semanas',
        'Aves',
        'Línea',
        'Responsable',
        'Certificados',
        'Informe',
      ],
      for (final lote in _filtered)
        [
          lote.fechaIngreso,
          lote.horaIngreso,
          lote.galpon,
          lote.pesoPromedio,
          '${lote.semanasVida}',
          '${lote.numAves}',
          lote.linea,
          lote.responsable,
          lote.certificadoNombre ??
              (lote.certificados ? 'Disponible' : 'No disponible'),
          lote.informe ? 'Sí' : 'No',
        ],
    ];
    final csv = rows.map((row) => row.map(csvValue).join(',')).join('\n');
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) {
      showAppSnackBar(context, '${_filtered.length} registros CSV copiados');
    }
  }

  DataRow _buildRow(Lote l) {
    return DataRow(
      cells: [
        DataCell(Text(l.fechaIngreso)),
        DataCell(Text(l.horaIngreso)),
        DataCell(
          Text(l.galpon, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        DataCell(Text(l.pesoPromedio)),
        DataCell(Text('${l.semanasVida}')),
        DataCell(Text(Formatters.number(l.numAves))),
        DataCell(Text(l.linea)),
        DataCell(Text(l.responsable)),
        DataCell(
          Tooltip(
            message:
                l.certificadoNombre ??
                (l.certificados ? 'Disponible' : 'Sin certificado'),
            child: Icon(
              l.certificadoNombre != null
                  ? Icons.attach_file
                  : l.certificados
                  ? Icons.verified
                  : Icons.verified_outlined,
              color: l.certificados ? AppColors.success : AppColors.textMuted,
              size: 20,
            ),
          ),
        ),
        DataCell(
          l.informe
              ? Tooltip(
                  message: 'Ver informe',
                  child: GestureDetector(
                    onTap: () => _showViewLoteDialog(l),
                    child: const Icon(
                      Icons.description,
                      color: AppColors.info,
                      size: 20,
                    ),
                  ),
                )
              : const Text('-', style: TextStyle(color: AppColors.textMuted)),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Ver detalles'.tr,
                icon: const Icon(
                  Icons.visibility_outlined,
                  color: AppColors.info,
                  size: 20,
                ),
                onPressed: () => _showViewLoteDialog(l),
              ),
              IconButton(
                tooltip: 'Editar'.tr,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.success,
                  size: 20,
                ),
                onPressed: () => _showEditLoteDialog(l),
              ),
              IconButton(
                tooltip: 'Eliminar'.tr,
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.danger,
                  size: 20,
                ),
                onPressed: () => _deleteLote(l),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddLoteDialog() {
    final fechaCtrl = TextEditingController(text: Formatters.today());
    final horaCtrl = TextEditingController(
      text: AppState.instance.defaultEntryTime,
    );
    String? galpon = _galponesOptions.first;

    final peso = TextEditingController();
    final numAves = TextEditingController();
    final semanas = TextEditingController();
    var semanaEditadaManualmente = false;

    String? linea = _lineasOptions.first;

    void actualizarEdadPorPeso(StateSetter setDialogState) {
      if (semanaEditadaManualmente) return;
      final pesoGramos = _pesoIngresadoEnGramos(peso.text);
      if (pesoGramos == null) {
        setDialogState(semanas.clear);
        return;
      }
      setDialogState(() {
        semanas.text = '${Lote.edadAproximadaDesdePeso(pesoGramos, linea!)}';
      });
    }

    final responsable = TextEditingController(text: 'Instructor Líder (Admin)');
    String? certificadoNombre;
    Uint8List? certificadoContenido;
    final observacionesCtrl = TextEditingController();

    showFormDialog(
      context,
      title: 'Nuevo Galpón',
      child: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _responsiveFields(ctx, [
              _labeledField(
                'FECHA DE INGRESO',
                AppDateField(controller: fechaCtrl),
              ),
              _labeledField(
                'HORA DE INGRESO',
                AppTimeField(controller: horaCtrl),
              ),
              _labeledField(
                'GALPÓN',
                DropdownButtonFormField<String>(
                  initialValue: galpon,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    hintText: 'Seleccionar galpón...',
                  ),
                  items: _galponesOptions.map((g) {
                    return DropdownMenuItem(value: g, child: Text(g));
                  }).toList(),
                  onChanged: (v) => setDialogState(() => galpon = v),
                ),
                required: true,
              ),
            ]),
            const SizedBox(height: 14),
            _responsiveFields(ctx, [
              _labeledField(
                'PESO PROMEDIO (g)',
                TextField(
                  controller: peso,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(hintText: 'Ej. 1200'),
                  onChanged: (_) => actualizarEdadPorPeso(setDialogState),
                ),
              ),
              _labeledField(
                'NÚMERO DE AVES',
                TextField(
                  controller: numAves,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Cantidad de aves',
                  ),
                ),
              ),
              _labeledField(
                'SEMANA DE VIDA',
                TextField(
                  controller: semanas,
                  decoration: const InputDecoration(
                    hintText: 'Se calcula según el peso',
                    suffixText: 'sem.',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => semanaEditadaManualmente = true,
                ),
              ),
            ]),
            const SizedBox(height: 14),
            _responsiveFields(ctx, [
              _labeledField(
                'LÍNEA DE AVES',
                DropdownButtonFormField<String>(
                  initialValue: linea,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    hintText: 'Seleccionar línea...',
                  ),
                  items: _lineasOptions.map((l) {
                    return DropdownMenuItem(value: l, child: Text(l));
                  }).toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    linea = v;
                    actualizarEdadPorPeso(setDialogState);
                  },
                ),
              ),
              _labeledField('RESPONSABLE', TextField(controller: responsable)),
              _labeledField(
                'CERTIFICADOS',
                _certificatePicker(
                  fileName: certificadoNombre,
                  onSelect: () async {
                    final file = await _pickCertificate();
                    if (file == null || !mounted) return;
                    setDialogState(() {
                      certificadoNombre = file.name;
                      certificadoContenido = file.bytes;
                    });
                  },
                  onRemove: certificadoNombre == null
                      ? null
                      : () => setDialogState(() {
                          certificadoNombre = null;
                          certificadoContenido = null;
                        }),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            _labeledField(
              'OBSERVACIONES',
              TextField(
                controller: observacionesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText:
                      'Escribe aquí cualquier observación o nota del lote',
                ),
              ),
            ),
          ],
        ),
      ),
      onSave: () {
        if (galpon == null || galpon!.trim().isEmpty) {
          showAppSnackBar(context, 'El galpón es obligatorio', error: true);
          return;
        }
        final pesoGramos = _pesoIngresadoEnGramos(peso.text);
        final semanaIngresada = _semanaIngresada(semanas.text);
        _state.addLote(
          Lote(
            id: _state.nextLoteId(),
            fechaIngreso: fechaCtrl.text.trim().isEmpty
                ? Formatters.today()
                : fechaCtrl.text.trim(),
            horaIngreso: horaCtrl.text.trim().isEmpty
                ? Formatters.nowTime()
                : horaCtrl.text.trim(),
            galpon: galpon!,
            pesoPromedio: pesoGramos == null ? '--' : '$pesoGramos g',
            semanasVida:
                semanaIngresada ??
                (pesoGramos == null
                    ? 0
                    : Lote.edadAproximadaDesdePeso(pesoGramos, linea!)),
            numAves: int.tryParse(numAves.text.trim()) ?? 0,
            linea: linea ?? '--',
            responsable: responsable.text.trim().isEmpty
                ? '--'
                : responsable.text.trim(),
            certificados: certificadoNombre != null,
            certificadoNombre: certificadoNombre,
            certificadoContenido: certificadoContenido,
            informe: false,
          ),
        );
        _searchController.clear();
        setState(() {
          _page = (_state.lotes.length - 1) ~/ _pageSize;
        });
        showAppToast(
          context,
          title: '¡Registro guardado!',
          message: 'El lote se ha agregado correctamente.',
        );
      },
    );
  }

  void _showEditLoteDialog(Lote l) {
    final fechaCtrl = TextEditingController(text: l.fechaIngreso);
    final horaCtrl = TextEditingController(text: l.horaIngreso);
    String? galpon = _galponesOptions.contains(l.galpon)
        ? l.galpon
        : _galponesOptions.first;

    final pesoInicial = _pesoIngresadoEnGramos(l.pesoPromedio);
    final peso = TextEditingController(text: pesoInicial?.toString() ?? '');
    final semanas = TextEditingController(
      text: pesoInicial == null
          ? '${l.semanasVida}'
          : '${Lote.edadAproximadaDesdePeso(pesoInicial, l.linea)}',
    );
    var semanaEditadaManualmente = false;
    final numAves = TextEditingController(text: '${l.numAves}');

    String? linea = _lineasOptions.contains(l.linea)
        ? l.linea
        : _lineasOptions.first;

    void actualizarEdadPorPeso(StateSetter setDialogState) {
      if (semanaEditadaManualmente) return;
      final pesoGramos = _pesoIngresadoEnGramos(peso.text);
      setDialogState(() {
        semanas.text = pesoGramos == null
            ? ''
            : '${Lote.edadAproximadaDesdePeso(pesoGramos, linea!)}';
      });
    }

    final responsable = TextEditingController(text: l.responsable);
    bool certificados = l.certificados;
    String? certificadoNombre = l.certificadoNombre;
    Uint8List? certificadoContenido = l.certificadoContenido;
    final observacionesCtrl = TextEditingController();

    showFormDialog(
      context,
      title: 'Editar Galpón',
      child: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _responsiveFields(ctx, [
              _labeledField(
                'FECHA DE INGRESO',
                AppDateField(controller: fechaCtrl),
              ),
              _labeledField(
                'HORA DE INGRESO',
                AppTimeField(controller: horaCtrl),
              ),
              _labeledField(
                'GALPÓN',
                DropdownButtonFormField<String>(
                  initialValue: galpon,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    hintText: 'Seleccionar galpón...',
                  ),
                  items: _galponesOptions.map((g) {
                    return DropdownMenuItem(value: g, child: Text(g));
                  }).toList(),
                  onChanged: (v) => setDialogState(() => galpon = v),
                ),
                required: true,
              ),
            ]),
            const SizedBox(height: 14),
            _responsiveFields(ctx, [
              _labeledField(
                'PESO PROMEDIO (g)',
                TextField(
                  controller: peso,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(hintText: 'Ej. 1200'),
                  onChanged: (_) => actualizarEdadPorPeso(setDialogState),
                ),
              ),
              _labeledField(
                'NÚMERO DE AVES',
                TextField(
                  controller: numAves,
                  keyboardType: TextInputType.number,
                ),
              ),
              _labeledField(
                'SEMANA DE VIDA',
                TextField(
                  controller: semanas,
                  decoration: const InputDecoration(suffixText: 'sem.'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => semanaEditadaManualmente = true,
                ),
              ),
            ]),
            const SizedBox(height: 14),
            _responsiveFields(ctx, [
              _labeledField(
                'LÍNEA DE AVES',
                DropdownButtonFormField<String>(
                  initialValue: linea,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    hintText: 'Seleccionar línea...',
                  ),
                  items: _lineasOptions.map((item) {
                    return DropdownMenuItem(value: item, child: Text(item));
                  }).toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    linea = v;
                    actualizarEdadPorPeso(setDialogState);
                  },
                ),
              ),
              _labeledField('RESPONSABLE', TextField(controller: responsable)),
              _labeledField(
                'CERTIFICADOS',
                _certificatePicker(
                  fileName: certificadoNombre,
                  onSelect: () async {
                    final file = await _pickCertificate();
                    if (file == null || !mounted) return;
                    setDialogState(() {
                      certificadoNombre = file.name;
                      certificadoContenido = file.bytes;
                      certificados = true;
                    });
                  },
                  onRemove: certificadoNombre == null
                      ? null
                      : () => setDialogState(() {
                          certificadoNombre = null;
                          certificadoContenido = null;
                          certificados = false;
                        }),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            _labeledField(
              'OBSERVACIONES',
              TextField(
                controller: observacionesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText:
                      'Escribe aquí cualquier observación o nota del lote',
                ),
              ),
            ),
          ],
        ),
      ),
      onSave: () {
        if (galpon == null || galpon!.trim().isEmpty) {
          showAppSnackBar(context, 'El galpón es obligatorio', error: true);
          return;
        }
        final pesoGramos = _pesoIngresadoEnGramos(peso.text);
        final semanaIngresada = _semanaIngresada(semanas.text);
        _state.updateLote(
          Lote(
            id: l.id,
            fechaIngreso: fechaCtrl.text.trim().isEmpty
                ? l.fechaIngreso
                : fechaCtrl.text.trim(),
            horaIngreso: horaCtrl.text.trim().isEmpty
                ? l.horaIngreso
                : horaCtrl.text.trim(),
            galpon: galpon!,
            pesoPromedio: pesoGramos == null ? l.pesoPromedio : '$pesoGramos g',
            semanasVida:
                semanaIngresada ??
                (pesoGramos == null
                    ? l.semanasVida
                    : Lote.edadAproximadaDesdePeso(pesoGramos, linea!)),
            numAves: int.tryParse(numAves.text.trim()) ?? l.numAves,
            linea: linea ?? l.linea,
            responsable: responsable.text.trim().isEmpty
                ? '--'
                : responsable.text.trim(),
            certificados: certificados,
            certificadoNombre: certificadoNombre,
            certificadoContenido: certificadoContenido,
            informe: l.informe,
          ),
        );
        showAppToast(
          context,
          title: '¡Registro actualizado!',
          message: 'El lote se ha actualizado correctamente.',
        );
      },
    );
  }

  Future<void> _deleteLote(Lote lote) async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar galpón',
      message: '¿Deseas eliminar ${lote.galpon}?',
    );
    if (!mounted) return;
    if (ok) {
      _state.removeLote(lote.id);
      final pageCount = _filtered.isEmpty
          ? 1
          : (_filtered.length - 1) ~/ _pageSize + 1;
      if (_page >= pageCount) _page = pageCount - 1;
      showAppToast(
        context,
        title: '¡Registro eliminado!',
        message: 'El lote se ha eliminado correctamente.',
        isDelete: true,
      );
    }
  }

  void _showViewLoteDialog(Lote l) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.home_work_outlined, color: AppColors.primary),
            const SizedBox(width: 8),
            Text('Detalles: ${l.galpon}'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Galpón', l.galpon),
              _detailRow('Fecha de ingreso', l.fechaIngreso),
              _detailRow('Hora de ingreso', l.horaIngreso),
              _detailRow('Peso promedio', l.pesoPromedio),
              _detailRow('Semana de vida', '${l.semanasVida} sem'),
              _detailRow('Número de aves', Formatters.number(l.numAves)),
              _detailRow('Línea', l.linea),
              _detailRow('Responsable', l.responsable),
              _detailRow(
                'Certificados',
                l.certificadoNombre ??
                    (l.certificados ? 'Disponible' : 'No disponible'),
              ),
              if (l.certificadoNombre != null)
                _detailRow(
                  'Archivo adjunto',
                  '${l.certificadoNombre} (${_formatFileSize(l.certificadoContenido?.length ?? 0)})',
                ),
              _detailRow('Informe', l.informe ? 'Sí' : 'No'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cerrar'.tr),
          ),
        ],
      ),
    );
  }

  Widget _certificatePicker({
    required String? fileName,
    required VoidCallback onSelect,
    VoidCallback? onRemove,
  }) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onSelect,
            icon: const Icon(Icons.cloud_upload_outlined, size: 18),
            label: Text(
              fileName ?? 'Seleccionar archivo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              backgroundColor: Theme.of(context).inputDecorationTheme.fillColor,
              minimumSize: const Size.fromHeight(48),
              side: BorderSide(color: Theme.of(context).dividerColor),
              foregroundColor: AppColors.textMuted,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        if (onRemove != null)
          IconButton(
            tooltip: 'Quitar archivo',
            onPressed: onRemove,
            icon: const Icon(Icons.close),
          ),
      ],
    );
  }

  Future<({String name, Uint8List bytes})?> _pickCertificate() async {
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Seleccionar certificado',
      );
      if (file == null) return null;
      return (name: file.name, bytes: await file.readAsBytes());
    } on PlatformException catch (error) {
      if (mounted) {
        showAppSnackBar(
          context,
          'No se pudo seleccionar el certificado: ${error.message ?? error.code}',
          error: true,
        );
      }
      return null;
    }
  }

  String _formatFileSize(int size) {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _detailRow(String label, String value) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
