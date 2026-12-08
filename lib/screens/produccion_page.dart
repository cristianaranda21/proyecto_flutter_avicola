import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

class ProduccionPage extends StatefulWidget {
  const ProduccionPage({super.key});

  @override
  State<ProduccionPage> createState() => _ProduccionPageState();
}

class _ProduccionPageState extends State<ProduccionPage> {
  String get _mesActual {
    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return meses[DateTime.now().month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance..ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.produccion,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Producción Diaria',
              subtitle: 'Registra y controla la recolección de huevos del día.',
              action: Builder(
                builder: (ctx) => ElevatedButton.icon(
                  onPressed: () => _showAddDialog(ctx),
                  icon: const Icon(Icons.add_box_outlined, size: 18),
                  label: const Text('Nuevo Registro'),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _kpiGrid(state),
            const SizedBox(height: 24),
            _conversionAlimenticiaCard(context, state),
            const SizedBox(height: 24),
            _produccionTable(context, state),
          ],
        ),
      ),
    );
  }

  // --- KPI GRID ---
  Widget _kpiGrid(AppState state) {
    final cards = [
      (
        'Total Huevos Hoy',
        Formatters.number(state.huevosHoy),
        Icons.egg_outlined,
        AppColors.primary,
      ),
      (
        'Edad de las Aves',
        '${state.edadAvesActual} Semanas',
        Icons.calendar_today_outlined,
        AppColors.info,
      ),
      (
        'Recolecciones Hoy',
        '${state.recoleccionesHoy}',
        Icons.layers_outlined,
        AppColors.warning,
      ),
      (
        'Galpón Monitoreado',
        state.galponMonitoreado,
        Icons.location_on_outlined,
        AppColors.emerald900,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 420
            ? 1
            : constraints.maxWidth < 1100
            ? 2
            : 4;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: columns == 1
              ? 3.2
              : columns == 2
              ? (constraints.maxWidth < 360 ? 1.35 : 1.65)
              : 1.6,
          children: [
            for (final c in cards)
              StatCard(label: c.$1, value: c.$2, icon: c.$3),
          ],
        );
      },
    );
  }

  // --- CONVERSIÓN ALIMENTICIA CARD (IMAGEN 3) ---
  Widget _conversionAlimenticiaCard(BuildContext context, AppState state) {
    final totalHuevos = state.producciones.fold<int>(
      0,
      (sum, item) => sum + item.buenos + item.rotos + item.descarte,
    );
    final docenas = (totalHuevos / 12).toStringAsFixed(1);
    final theme = Theme.of(context);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 720;
              final title = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Conversión Alimenticia (CA) — $_mesActual',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: narrow ? double.infinity : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          Icons.calculate_outlined,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        Text(
                          'CA = K ÷ D',
                          style: TextStyle(
                            color: theme.textTheme.bodySmall?.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '•  D = huevos ÷ 12',
                          style: TextStyle(
                            color: theme.textTheme.bodySmall?.color,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '•  K = 115g × aves ÷ 1000',
                          style: TextStyle(
                            color: theme.textTheme.bodySmall?.color,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
              final button = ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _showGestionarAlimentoModal(context, state),
                icon: const Icon(Icons.tune, size: 18),
                label: const Text('Gestionar Alimento'),
              );
              return narrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [title, const SizedBox(height: 12), button],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: title),
                        const SizedBox(width: 16),
                        button,
                      ],
                    );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final tiles = [
                _metricTile(
                  context,
                  icon: Icons.inventory_2_outlined,
                  accentColor: AppColors.primary,
                  title: 'ALIMENTO DEL MES',
                  value: '${state.alimentoConsumidoHoy.toStringAsFixed(1)} kg',
                  subtitle: 'Ref. diaria: 172.5 kg (1500 aves × 115 g)',
                ),
                _metricTile(
                  context,
                  icon: Icons.egg_outlined,
                  accentColor: AppColors.info,
                  title: 'DOCENAS DEL MES',
                  value: '$docenas doc.',
                  subtitle:
                      '$totalHuevos huevos ÷ 12  •  B:${state.huevosHoy} R:1226 D:14',
                ),
                _metricTile(
                  context,
                  icon: Icons.analytics_outlined,
                  accentColor: AppColors.success,
                  title: 'CA — MENSUAL',
                  value: '— kg/docena',
                  subtitle: 'Óptimo industria: 1.3 – 1.8 kg/doc.',
                  badge: 'Sin datos',
                  highlighted: true,
                ),
              ];

              if (width >= 820) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < tiles.length; i++) ...[
                        Expanded(child: tiles[i]),
                        if (i < tiles.length - 1) const SizedBox(width: 16),
                      ],
                    ],
                  ),
                );
              }

              if (width >= 540) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: tiles[0]),
                          const SizedBox(width: 12),
                          Expanded(child: tiles[1]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    tiles[2],
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < tiles.length; i++) ...[
                    tiles[i],
                    if (i < tiles.length - 1) const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _metricTile(
    BuildContext context, {
    required IconData icon,
    required Color accentColor,
    required String title,
    required String value,
    required String subtitle,
    String? badge,
    bool highlighted = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = highlighted
        ? AppColors.success.withValues(alpha: isDark ? 0.16 : 0.10)
        : theme.scaffoldBackgroundColor;
    final borderColor = highlighted
        ? AppColors.success.withValues(alpha: 0.35)
        : theme.dividerColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 16, color: accentColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: highlighted
                        ? AppColors.success
                        : theme.textTheme.bodySmall?.color,
                  ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
  }

  // --- TABLA PRODUCCIONES PENDIENTES (IMAGEN 2) ---
  Widget _produccionTable(BuildContext context, AppState state) {
    final rows = state.producciones
        .where((p) => !state.isProduccionClasificada(p.id))
        .toList();
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final headerTitle = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Producciones Pendientes',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'Registros creados que aún no se han clasificado.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                );
                final headerActions = Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${rows.length} pendientes',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Ver Todo el Historial'),
                    ),
                  ],
                );
                return constraints.maxWidth < 700
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          headerTitle,
                          const SizedBox(height: 10),
                          headerActions,
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: headerTitle),
                          headerActions,
                        ],
                      );
              },
            ),
          ),
          const Divider(height: 1),
          if (rows.isEmpty)
            const EmptyState(
              icon: Icons.egg_outlined,
              message: 'No hay producciones pendientes de clasificar.',
            )
          else if (MediaQuery.sizeOf(context).width < 700)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final p in rows)
                    Card(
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
                                    p.galpon,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${p.fecha}${p.hora.isEmpty ? '' : ' · ${p.hora}'}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${p.linea} · ${state.edadAvesActualParaGalpon(p.galpon)} sem.',
                            ),
                            Text(
                              'Buenos: ${p.buenos} · Rotos: ${p.rotos} · Descarte: ${p.descarte}',
                            ),
                            Text(
                              p.trabajador,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                ElevatedButton(
                                  onPressed: () =>
                                      _clasificarHuevos(context, state, p),
                                  child: const Text('Clasificar'),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.danger,
                                    size: 20,
                                  ),
                                  onPressed: () => _confirmarEliminarProduccion(
                                    context,
                                    state,
                                    p,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('FECHA')),
                  DataColumn(label: Text('HORA')),
                  DataColumn(label: Text('JORNADA')),
                  DataColumn(label: Text('GALPÓN')),
                  DataColumn(label: Text('LÍNEA')),
                  DataColumn(label: Text('EDAD')),
                  DataColumn(label: Text('BUENOS')),
                  DataColumn(label: Text('ROTOS')),
                  DataColumn(label: Text('DESCARTE')),
                  DataColumn(label: Text('TRABAJADOR')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                rows: [
                  for (final p in rows)
                    DataRow(
                      cells: [
                        DataCell(Text(p.fecha)),
                        DataCell(Text(p.hora.isEmpty ? '--' : p.hora)),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Mañana',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            p.galpon,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataCell(Text(p.linea)),
                        DataCell(
                          Text(
                            '${state.edadAvesActualParaGalpon(p.galpon)} Sem.',
                          ),
                        ),
                        DataCell(
                          Text(
                            '${p.buenos}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${p.rotos}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataCell(Text('${p.descarte}')),
                        DataCell(Text(p.trabajador)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.lime.shade700,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                ),
                                onPressed: () {
                                  // Redireccionar/Transferir la cantidad exacta de huevos buenos para clasificar
                                  _clasificarHuevos(context, state, p);
                                },
                                child: const Text('Clasificar'),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.danger,
                                  size: 18,
                                ),
                                onPressed: () => _confirmarEliminarProduccion(
                                  context,
                                  state,
                                  p,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // --- BOTÓN CLASIFICAR HUEVOS ---
  void _clasificarHuevos(
    BuildContext context,
    AppState state,
    ProduccionDiaria p,
  ) {
    // Redirecciona los huevos buenos a la sección de clasificación con la cantidad exacta
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.clasificacion,
      arguments: {
        'buenos': p.buenos,
        'galpon': p.galpon,
        'fecha': p.fecha,
        'produccionId': p.id,
      },
    );
  }

  Future<void> _confirmarEliminarProduccion(
    BuildContext context,
    AppState state,
    ProduccionDiaria p,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar producción',
      message:
          '¿Estás seguro de eliminar el registro de producción ${p.id} (${p.galpon})?',
    );
    if (ok) {
      state.removeProduccion(p.id);
      if (context.mounted) {
        showAppToast(
          context,
          title: '¡Registro eliminado!',
          message: 'La producción se ha eliminado correctamente.',
          isDelete: true,
        );
      }
    }
  }

  // --- DIÁLOGO DE NUEVA RECOLECCIÓN (IMAGEN 1) ---
  void _showAddDialog(BuildContext context) {
    final state = AppState.instance;

    const lineasGeneticas = ['Hy-Line Brown', 'Isa Brown', 'Lohmann Brown'];
    final fechaCtrl = TextEditingController(text: Formatters.today());
    String selectedGalpon = state.galpones.first;
    final edadCtrl = TextEditingController(
      text: '${state.edadAvesActualParaGalpon(selectedGalpon)}',
    );
    final trabajadorCtrl = TextEditingController(
      text: state.session?.name ?? 'Instructor Líder (Admin)',
    );
    final horaCtrl = TextEditingController(text: Formatters.nowTime());
    final descarteCtrl = TextEditingController(text: '0');
    final buenosCtrl = TextEditingController();
    final rotosCtrl = TextEditingController(text: '0');
    final notasCtrl = TextEditingController();

    String selectedJornada = 'Mañana';
    String? selectedLinea = state.lineaGeneticaParaGalpon(selectedGalpon);

    final jornadas = ['Mañana', 'Tarde', 'Noche'];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          void resetForm() {
            fechaCtrl.text = Formatters.today();
            edadCtrl.text =
                '${state.edadAvesActualParaGalpon(state.galpones.first)}';
            trabajadorCtrl.text =
                state.session?.name ?? 'Instructor Líder (Admin)';
            horaCtrl.text = Formatters.nowTime();
            descarteCtrl.text = '0';
            buenosCtrl.clear();
            rotosCtrl.text = '0';
            notasCtrl.clear();
            setDialogState(() {
              selectedGalpon = state.galpones.first;
              selectedJornada = 'Mañana';
              selectedLinea = state.lineaGeneticaParaGalpon(selectedGalpon);
            });
          }

          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 24,
            ),
            constraints: const BoxConstraints(maxWidth: 640),
            title: Row(
              children: [
                const Icon(Icons.edit_note, color: AppColors.emerald900),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Nueva Recolección de Huevos',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(dialogCtx),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _responsiveInputPair(
                    context,
                    _buildInputColumn(
                      'FECHA DE RECOLECCIÓN *',
                      AppDateField(controller: fechaCtrl),
                    ),
                    _buildInputColumn(
                      'EDAD EN SEMANAS *',
                      TextField(
                        controller: edadCtrl,
                        readOnly: true,
                        decoration: const InputDecoration(suffixText: 'sem.'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _responsiveInputPair(
                    context,
                    _buildInputColumn(
                      'NOMBRE DEL TRABAJADOR *',
                      TextField(controller: trabajadorCtrl),
                    ),
                    _buildInputColumn(
                      'GALPÓN / ORIGEN *',
                      DropdownButtonFormField<String>(
                        initialValue: selectedGalpon,
                        isExpanded: true,
                        items: state.galpones
                            .map(
                              (g) => DropdownMenuItem(value: g, child: Text(g)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedGalpon = val;
                              edadCtrl.text =
                                  '${state.edadAvesActualParaGalpon(val)}';
                              selectedLinea = state.lineaGeneticaParaGalpon(
                                val,
                              );
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _responsiveInputPair(
                    context,
                    _buildInputColumn(
                      'HORA DE RECOLECCIÓN *',
                      AppTimeField(controller: horaCtrl),
                    ),
                    _buildInputColumn(
                      'JORNADA *',
                      DropdownButtonFormField<String>(
                        initialValue: selectedJornada,
                        isExpanded: true,
                        items: jornadas
                            .map(
                              (j) => DropdownMenuItem(value: j, child: Text(j)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedJornada = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _responsiveInputPair(
                    context,
                    _buildInputColumn(
                      'LÍNEA GENÉTICA *',
                      DropdownButtonFormField<String>(
                        key: ValueKey(selectedGalpon),
                        initialValue: selectedLinea,
                        isExpanded: true,
                        hint: const Text('Seleccionar línea'),
                        items:
                            [
                                  ...lineasGeneticas,
                                  if (selectedLinea != null &&
                                      !lineasGeneticas.contains(selectedLinea))
                                    selectedLinea!,
                                ]
                                .map(
                                  (l) => DropdownMenuItem(
                                    value: l,
                                    child: Text(l),
                                  ),
                                )
                                .toList(),
                        onChanged: (val) {
                          setDialogState(() => selectedLinea = val);
                        },
                      ),
                    ),
                    _buildInputColumn(
                      'DESCARTE *',
                      TextField(
                        controller: descarteCtrl,
                        decoration: const InputDecoration(hintText: 'ej. 0'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _responsiveInputPair(
                    context,
                    _buildInputColumn(
                      'HUEVOS BUENOS *',
                      TextField(
                        controller: buenosCtrl,
                        decoration: const InputDecoration(hintText: 'ej. 450'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    _buildInputColumn(
                      'HUEVOS ROTOS *',
                      TextField(
                        controller: rotosCtrl,
                        decoration: const InputDecoration(hintText: 'ej. 2'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInputColumn(
                    'NOTAS (Opcional)',
                    TextField(
                      controller: notasCtrl,
                      decoration: const InputDecoration(
                        hintText: 'ej., Huevos dañados encontrados',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _responsiveInputPair(
                    context,
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () {
                        final b = int.tryParse(buenosCtrl.text.trim()) ?? 0;
                        if (b <= 0) {
                          showAppSnackBar(
                            context,
                            'Ingresa una cantidad válida de huevos',
                            error: true,
                          );
                          return;
                        }
                        state.addProduccion(
                          ProduccionDiaria(
                            id: state.nextProduccionId(),
                            fecha: fechaCtrl.text,
                            hora: horaCtrl.text,
                            galpon: selectedGalpon,
                            lote: 'Lote 2026-A',
                            linea: selectedLinea ?? 'N/A',
                            edadSemanas: int.tryParse(edadCtrl.text) ?? 0,
                            buenos: b,
                            rotos: int.tryParse(rotosCtrl.text) ?? 0,
                            descarte: int.tryParse(descarteCtrl.text) ?? 0,
                            trabajador: trabajadorCtrl.text,
                            alimentoKg: 0,
                          ),
                        );
                        Navigator.pop(dialogCtx);
                        setState(() {});
                        showAppToast(
                          context,
                          title: '¡Registro guardado!',
                          message:
                              'La producción se ha registrado correctamente.',
                        );
                      },
                      child: const Text(
                        'Guardar Registro',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: resetForm,
                      child: const Text(
                        'Limpiar',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- MODAL GESTIONAR ALIMENTO (IMAGEN 4) ---
  void _editarAlimentoSuministrado(
    BuildContext context,
    AppState state,
    RegistroAlimentoSuministrado registro,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => _EditarAlimentoSuministradoDialog(
        cantidadInicial: registro.cantidadKg,
        onGuardar: (cantidad) {
          state.updateAlimentoSuministrado(registro.id, cantidad);
          Navigator.pop(dialogCtx);
        },
      ),
    );
  }

  void _showGestionarAlimentoModal(BuildContext context, AppState state) {
    final gallinasCtrl = TextEditingController(text: '1500');
    final gAveDiaCtrl = TextEditingController(text: '115');
    final cantidadSuministradaCtrl = TextEditingController(text: '172.5');

    void agregarAlimento(BuildContext dialogContext) {
      final added = double.tryParse(cantidadSuministradaCtrl.text.trim());
      if (added == null || !added.isFinite || added <= 0) {
        showAppSnackBar(
          context,
          'Ingresa una cantidad válida de alimento',
          error: true,
        );
        return;
      }
      state.addAlimentoConsumido(added);
    }

    showDialog(
      context: context,
      builder: (dialogCtx) {
        final screenSize = MediaQuery.sizeOf(dialogCtx);
        final isCompact = screenSize.width < 700;
        return Dialog(
          insetPadding: EdgeInsets.symmetric(
            horizontal: isCompact ? 12 : 24,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 800,
              maxHeight: screenSize.height * 0.9,
            ),
            child: ListenableBuilder(
              listenable: state,
              builder: (context, _) => SingleChildScrollView(
                padding: EdgeInsets.all(isCompact ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.calculate_outlined,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Conversión Alimenticia — $_mesActual',
                                  maxLines: isCompact ? 2 : 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isCompact ? 16 : 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(dialogCtx),
                        ),
                      ],
                    ),
                    Text(
                      'D = Total huevos ÷ 12  •  K = (115 g × aves) ÷ 1000  •  CA = K ÷ D\nMétodo Opción B (acumulada) — Total kg mes ÷ Total docenas mes',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Flex(
                      direction: isCompact ? Axis.vertical : Axis.horizontal,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(
                          fit: isCompact ? FlexFit.loose : FlexFit.tight,
                          child: Container(
                            width: isCompact ? double.infinity : null,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.inventory_2_outlined,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    const Expanded(
                                      child: Text(
                                        'REGISTRAR ALIMENTO SUMINISTRADO',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.warning.withValues(
                                      alpha:
                                          Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? 0.14
                                          : 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.warning.withValues(
                                        alpha:
                                            Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? 0.45
                                            : 0.3,
                                      ),
                                    ),
                                  ),
                                  child: const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'K teórico diario (estándar 115 g/ave):',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.amber,
                                        ),
                                      ),
                                      Text(
                                        'K = (115 g × 1500 aves) ÷ 1000 = 172.5 kg/día\n= 3.5 bultos de 50 kg/día',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.amber,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                isCompact
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _buildInputColumn(
                                            'Nº GALLINAS',
                                            TextField(controller: gallinasCtrl),
                                          ),
                                          const SizedBox(height: 12),
                                          _buildInputColumn(
                                            'G / AVE / DÍA',
                                            TextField(controller: gAveDiaCtrl),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Expanded(
                                            child: _buildInputColumn(
                                              'Nº GALLINAS',
                                              TextField(
                                                controller: gallinasCtrl,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _buildInputColumn(
                                              'G / AVE / DÍA',
                                              TextField(
                                                controller: gAveDiaCtrl,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                const SizedBox(height: 12),
                                _buildInputColumn(
                                  'Cantidad suministrada (kg)',
                                  TextField(
                                    controller: cantidadSuministradaCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                isCompact
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.success,
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () =>
                                                agregarAlimento(dialogCtx),
                                            child: const Text(
                                              '+ Agregar al Mes',
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          OutlinedButton(
                                            onPressed: () {},
                                            child: const Text('Resetear'),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.success,
                                                foregroundColor: Colors.white,
                                              ),
                                              onPressed: () =>
                                                  agregarAlimento(dialogCtx),
                                              child: const Text(
                                                '+ Agregar al Mes',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton(
                                            onPressed: () {},
                                            child: const Text('Resetear'),
                                          ),
                                        ],
                                      ),
                                const SizedBox(height: 16),
                                Text(
                                  'ENTRADAS REGISTRADAS (${state.alimentosSuministrados.length})',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (state.alimentosSuministrados.isEmpty)
                                  const Text(
                                    'Aún no hay entradas registradas.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                for (final registro
                                    in state.alimentosSuministrados)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Theme.of(context).dividerColor,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${registro.fecha.year}-${registro.fecha.month.toString().padLeft(2, '0')}-${registro.fecha.day.toString().padLeft(2, '0')}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${registro.cantidadKg.toStringAsFixed(1)} kg',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Editar entrada',
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () =>
                                              _editarAlimentoSuministrado(
                                                dialogCtx,
                                                state,
                                                registro,
                                              ),
                                          icon: const Icon(
                                            Icons.edit,
                                            color: AppColors.success,
                                            size: 20,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Eliminar entrada',
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () =>
                                              state.removeAlimentoSuministrado(
                                                registro.id,
                                              ),
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: AppColors.danger,
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: isCompact ? 0 : 16,
                          height: isCompact ? 16 : 0,
                        ),
                        Flexible(
                          fit: isCompact ? FlexFit.loose : FlexFit.tight,
                          child: Container(
                            width: isCompact ? double.infinity : null,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.bar_chart, size: 18),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'ACUMULADO — $_mesActual',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'K — TOTAL ALIMENTO MES',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${state.alimentoConsumidoHoy.toStringAsFixed(1)} kg',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      'DOCENAS DEL MES',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {},
                                      child: const Text(
                                        'Resetear',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Text(
                                  '114.3 doc.',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  '1372 huevos ÷ 12',
                                  style: TextStyle(fontSize: 11),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    _statBox(
                                      'BUENOS',
                                      '132',
                                      Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer,
                                      Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                    ),
                                    const SizedBox(width: 6),
                                    _statBox(
                                      'ROTOS',
                                      '1,226',
                                      Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.warning.withValues(
                                              alpha: 0.16,
                                            )
                                          : Colors.orange.shade50,
                                      Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.warning
                                          : Colors.orange,
                                    ),
                                    const SizedBox(width: 6),
                                    _statBox(
                                      'DESCARTE',
                                      '14',
                                      Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.danger.withValues(
                                              alpha: 0.16,
                                            )
                                          : Colors.red.shade50,
                                      AppColors.danger,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            runSpacing: 8,
                            children: [
                              const Text(
                                'RESULTADO: CONVERSIÓN ALIMENTICIA (CA)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.emerald900,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'SIN DATOS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'CA = ${state.alimentoConsumidoHoy.toStringAsFixed(1)} kg ÷ 114.3 doc.',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ESCALA DE REFERENCIA INDUSTRIA AVÍCOLA (KG / DOCENA)',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isDark =
                                  Theme.of(context).brightness ==
                                  Brightness.dark;
                              final columns = constraints.maxWidth < 480
                                  ? 3
                                  : 5;
                              final badgeWidth =
                                  (constraints.maxWidth - (columns - 1) * 4) /
                                  columns;
                              final badges = <(String, String, Color)>[
                                (
                                  '≤ 1.3',
                                  'ÓPTIMO',
                                  isDark
                                      ? Colors.blue.withValues(alpha: 0.16)
                                      : Colors.blue.shade100,
                                ),
                                (
                                  '1.3 – 1.6',
                                  'EXCELENTE',
                                  isDark
                                      ? AppColors.primary.withValues(
                                          alpha: 0.16,
                                        )
                                      : AppColors.emerald100,
                                ),
                                (
                                  '1.6 – 1.8',
                                  'BUENO',
                                  isDark
                                      ? Colors.green.withValues(alpha: 0.16)
                                      : Colors.green.shade100,
                                ),
                                (
                                  '1.8 – 2.0',
                                  'REVISAR',
                                  isDark
                                      ? AppColors.warning.withValues(
                                          alpha: 0.16,
                                        )
                                      : Colors.amber.shade100,
                                ),
                                (
                                  '> 2.0',
                                  'DEFICIENTE',
                                  isDark
                                      ? AppColors.danger.withValues(alpha: 0.16)
                                      : Colors.red.shade100,
                                ),
                              ];
                              return Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  for (final badge in badges)
                                    SizedBox(
                                      width: badgeWidth,
                                      child: _scaleBadge(
                                        context,
                                        badge.$1,
                                        badge.$2,
                                        badge.$3,
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- HELPERS UI ---
  Widget _responsiveInputPair(
    BuildContext context,
    Widget first,
    Widget second,
  ) {
    return MediaQuery.sizeOf(context).width < 600
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 12), second],
          )
        : Row(
            children: [
              Expanded(child: first),
              const SizedBox(width: 12),
              Expanded(child: second),
            ],
          );
  }

  Widget _buildInputColumn(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }

  Widget _statBox(String label, String value, Color bg, Color textColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scaleBadge(
    BuildContext context,
    String range,
    String status,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            range,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
          Text(
            status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 8,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditarAlimentoSuministradoDialog extends StatefulWidget {
  const _EditarAlimentoSuministradoDialog({
    required this.cantidadInicial,
    required this.onGuardar,
  });

  final double cantidadInicial;
  final ValueChanged<double> onGuardar;

  @override
  State<_EditarAlimentoSuministradoDialog> createState() =>
      _EditarAlimentoSuministradoDialogState();
}

class _EditarAlimentoSuministradoDialogState
    extends State<_EditarAlimentoSuministradoDialog> {
  late final TextEditingController _cantidadCtrl;

  @override
  void initState() {
    super.initState();
    _cantidadCtrl = TextEditingController(
      text: widget.cantidadInicial.toString(),
    );
  }

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar alimento suministrado'),
      content: TextField(
        controller: _cantidadCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Cantidad suministrada (kg)',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final cantidad = double.tryParse(
              _cantidadCtrl.text.trim().replaceAll(',', '.'),
            );
            if (cantidad == null || !cantidad.isFinite || cantidad <= 0) {
              showAppSnackBar(
                context,
                'Ingresa una cantidad válida de alimento',
                error: true,
              );
              return;
            }
            widget.onGuardar(cantidad);
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
