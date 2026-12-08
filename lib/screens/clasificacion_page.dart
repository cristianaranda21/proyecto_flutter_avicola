import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

class ClasificacionPage extends StatefulWidget {
  const ClasificacionPage({super.key});

  @override
  State<ClasificacionPage> createState() => _ClasificacionPageState();
}

class _ClasificacionPageState extends State<ClasificacionPage> {
  final TextEditingController _filtroGalpon = TextEditingController();
  bool _checkedArguments = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checkedArguments) {
      _checkedArguments = true;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('buenos')) {
        final buenos = args['buenos'] as int? ?? 0;
        final galpon = args['galpon'] as String?;
        final fecha = args['fecha'] as String?;
        final produccionId = args['produccionId'] as String?;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _showAddWizardDialog(
              context,
              initialBuenos: buenos,
              initialGalpon: galpon,
              initialFecha: fecha,
              produccionId: produccionId,
            );
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _filtroGalpon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance..ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.clasificacion,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final produccionesPendientes = state.producciones
              .where((p) => !state.isProduccionClasificada(p.id))
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Registro de Clasificación de Huevos',
                subtitle:
                    'Control y seguimiento de recolección diaria — Unidad Avícola SENA',
                action: LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    width: constraints.maxWidth < 460 ? double.infinity : null,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (produccionesPendientes.isEmpty) {
                          showAppSnackBar(
                            context,
                            'No hay producciones pendientes. Registra huevos en Producción para clasificar.',
                          );
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.produccion,
                          );
                          return;
                        }
                        _showSelectProduccionDialog(
                          context,
                          produccionesPendientes,
                        );
                      },
                      icon: Icon(
                        produccionesPendientes.isEmpty
                            ? Icons.egg_outlined
                            : Icons.checklist_outlined,
                        size: 20,
                      ),
                      label: Text(
                        produccionesPendientes.isEmpty
                            ? 'Ir a Producción'
                            : 'Clasificar Producción (${produccionesPendientes.length})',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildHistorial(context, state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistorial(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    final filtro = _filtroGalpon.text.trim().toLowerCase();
    final clasificacionesFiltradas = state.clasificaciones.where((c) {
      if (filtro.isEmpty) return true;
      return c.galpon.toLowerCase().contains(filtro);
    }).toList();

    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 600;
                return narrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Historial de Clasificación',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _filterField(double.infinity),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Historial de Clasificación',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          _filterField(220),
                        ],
                      );
              },
            ),
          ),
          const Divider(height: 1),
          if (clasificacionesFiltradas.isEmpty)
            const EmptyState(
              icon: Icons.egg_alt_outlined,
              message: 'No se encontraron registros de clasificación',
              hint:
                  'Clasifica una recolección pendiente desde Producción para comenzar el historial.',
            )
          else if (MediaQuery.sizeOf(context).width < 700)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final c in clasificacionesFiltradas)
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
                                    c.galpon,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Text(
                                  Formatters.currency(c.totalDinero),
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${c.id} · ${c.fecha}${c.hora.isEmpty ? '' : ' · ${c.hora}'}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                if (c.produccionId != null)
                                  _linkedBadge(c.produccionId!),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${Formatters.number(c.produccionHoy)} uds · ${_formatearPanalesClasificacion(c)}',
                            ),
                            Text(
                              'Sobrantes: ${c.sobrantesSiguiente} uds · ${c.responsable}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _actionButtons(context, state, c),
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
                  DataColumn(label: Text('ID / FECHA')),
                  DataColumn(label: Text('GALPÓN')),
                  DataColumn(label: Text('PRODUCCIÓN HOY')),
                  DataColumn(label: Text('SOBRANTES SIG.')),
                  DataColumn(label: Text('TOTAL DINERO')),
                  DataColumn(label: Text('RESPONSABLE')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                rows: [
                  for (final c in clasificacionesFiltradas)
                    DataRow(
                      cells: [
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    c.id,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (c.produccionId != null) ...[
                                    const SizedBox(width: 6),
                                    _linkedBadge(c.produccionId!),
                                  ],
                                ],
                              ),
                              Text(
                                c.hora.isEmpty
                                    ? c.fecha
                                    : '${c.fecha} · ${c.hora}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          Chip(
                            label: Text(
                              c.galpon,
                              style: const TextStyle(fontSize: 12),
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${Formatters.number(c.produccionHoy)} UDS',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                _formatearPanalesClasificacion(c),
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          Text(
                            '${c.sobrantesSiguiente} UDS',
                            style: TextStyle(
                              color: Colors.amber.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            Formatters.currency(c.totalDinero),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                        DataCell(Text(c.responsable)),
                        DataCell(_actionButtons(context, state, c)),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _linkedBadge(String produccionId) {
    return Tooltip(
      message: 'Vinculado a producción $produccionId',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.link, size: 11, color: AppColors.success),
            const SizedBox(width: 3),
            Text(
              produccionId,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons(BuildContext context, AppState state, Clasificacion c) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final neutralColor = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _actionIconBox(
          tooltip: 'Editar clasificación',
          icon: Icons.edit_outlined,
          color: AppColors.info,
          backgroundColor: AppColors.info.withValues(
            alpha: isDark ? 0.22 : 0.12,
          ),
          onPressed: () => _showAddWizardDialog(context, existing: c),
        ),
        _actionIconBox(
          tooltip: 'Mandar a Finanzas',
          icon: Icons.attach_money,
          color: AppColors.success,
          backgroundColor: AppColors.success.withValues(
            alpha: isDark ? 0.22 : 0.14,
          ),
          onPressed: () => _mandarAFinanzas(context, c),
        ),
        _actionIconBox(
          tooltip: 'Ver detalle',
          icon: Icons.visibility_outlined,
          color: neutralColor,
          backgroundColor: neutralColor.withValues(alpha: isDark ? 0.14 : 0.08),
          onPressed: () => _showDetalleDialog(context, state, c),
        ),
        _actionIconBox(
          tooltip: 'Eliminar Registro',
          icon: Icons.delete_outline,
          color: AppColors.danger,
          backgroundColor: AppColors.danger.withValues(
            alpha: isDark ? 0.22 : 0.10,
          ),
          onPressed: () => _confirmarEliminado(context, state, c.id),
        ),
      ],
    );
  }

  Widget _actionIconBox({
    required String tooltip,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }

  void _showSelectProduccionDialog(
    BuildContext context,
    List<ProduccionDiaria> pendientes,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 560),
        title: Row(
          children: [
            const Icon(Icons.link, color: AppColors.primary),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Seleccionar Producción para Clasificar',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(dialogCtx).pop(),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Solo se pueden clasificar huevos provenientes de un registro de Producción pendiente.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                for (final p in pendientes)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.primary.withValues(
                                  alpha: 0.14,
                                ),
                                child: const Icon(
                                  Icons.egg_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${p.galpon} · ${Formatters.number(p.buenos)} huevos buenos',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${p.id} · ${p.fecha}${p.hora.isEmpty ? '' : ' · ${p.hora}'} · ${p.trabajador}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(dialogCtx).pop();
                                _showAddWizardDialog(
                                  context,
                                  initialBuenos: p.buenos,
                                  initialGalpon: p.galpon,
                                  initialFecha: p.fecha,
                                  produccionId: p.id,
                                );
                              },
                              child: const Text('Clasificar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _showDetalleDialog(
    BuildContext context,
    AppState state,
    Clasificacion c,
  ) {
    final linkedProduccion = c.produccionId == null
        ? null
        : state.producciones.where((p) => p.id == c.produccionId).firstOrNull;
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 620),
        title: Row(
          children: [
            const Icon(Icons.visibility_outlined, color: AppColors.info),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Detalle de Clasificación ${c.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(dialogCtx).pop(),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(label: c.galpon, color: AppColors.info),
                  if (c.produccionId != null) _linkedBadge(c.produccionId!),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Fecha: ${c.fecha}${c.hora.isEmpty ? '' : ' · ${c.hora}'}',
                style: const TextStyle(fontSize: 13),
              ),
              Text(
                'Responsable: ${c.responsable}',
                style: const TextStyle(fontSize: 13),
              ),
              if (linkedProduccion != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Producción vinculada: ${linkedProduccion.id} (${Formatters.number(linkedProduccion.buenos)} buenos)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const Divider(height: 24),
              for (final tipo in Clasificacion.tipoKeys) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Tipo $tipo',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('${c.tipos[tipo] ?? 0} uds'),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${(c.tipos[tipo] ?? 0) ~/ 30} panales',
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          Formatters.currency(
                            ((c.tipos[tipo] ?? 0) ~/ 30) *
                                (Clasificacion.precios[tipo] ?? 0),
                          ),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Divider(height: 24),
              Wrap(
                spacing: 20,
                runSpacing: 8,
                children: [
                  Text(
                    'Total: ${Formatters.number(c.produccionHoy)} uds',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Panales: ${c.totalPanales}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Sobrantes: ${c.sobrantesSiguiente} uds',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.amber.shade800,
                    ),
                  ),
                  Text(
                    'Total Dinero: ${Formatters.currency(c.totalDinero)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              if (c.observaciones.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Observaciones: ${c.observaciones}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cerrar'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              _showAddWizardDialog(context, existing: c);
            },
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Editar'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              _mandarAFinanzas(context, c);
            },
            icon: const Icon(Icons.attach_money, size: 18),
            label: const Text('Mandar a Finanzas'),
          ),
        ],
      ),
    );
  }

  Widget _filterField(double width) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: _filtroGalpon,
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Filtrar por galpón...',
          prefixIcon: const Icon(Icons.search, size: 18),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 12,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  // DIÁLOGO CON LOS 2 PASOS / FORMULARIOS
  void _showAddWizardDialog(
    BuildContext context, {
    int? initialBuenos,
    String? initialGalpon,
    String? initialFecha,
    String? produccionId,
    Clasificacion? existing,
  }) {
    final state = AppState.instance;
    int currentStep = 1;
    final linkedProduccionId = existing?.produccionId ?? produccionId;
    final linkedProduccion = linkedProduccionId == null
        ? null
        : state.producciones
              .where((p) => p.id == linkedProduccionId)
              .firstOrNull;
    final effectiveInitialBuenos =
        initialBuenos ?? linkedProduccion?.buenos ?? existing?.produccionHoy;

    final consecutivoCtrl = TextEditingController(
      text: existing?.id ?? state.nextClasificacionId(),
    );
    final fechaCtrl = TextEditingController(
      text: existing?.fecha ?? initialFecha ?? Formatters.today(),
    );
    final horaCtrl = TextEditingController(
      text: existing?.hora ?? Formatters.nowTime(),
    );
    final availableGalpones = state.galpones;

    String? galponSeleccionado =
        (existing?.galpon != null &&
            availableGalpones.contains(existing!.galpon))
        ? existing.galpon
        : (initialGalpon != null && availableGalpones.contains(initialGalpon))
        ? initialGalpon
        : availableGalpones.first;
    final responsableController = TextEditingController(
      text: existing?.responsable ?? state.session?.name ?? '',
    );
    final observacionesController = TextEditingController(
      text: existing?.observaciones ?? '',
    );

    final counts = {
      for (final k in Clasificacion.tipoKeys)
        k: TextEditingController(text: '${existing?.tipos[k] ?? 0}'),
    };

    final anteriores = {for (final k in Clasificacion.tipoKeys) k: 0};

    final navigator = Navigator.of(context, rootNavigator: true);
    final dialogRoute = DialogRoute<void>(
      context: context,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setStepState) {
            int totalUnidades = 0;
            int totalPanales = 0;
            double totalDinero = 0.0;
            var totalSobrantes = 0;

            counts.forEach((k, controller) {
              final v = int.tryParse(controller.text.trim()) ?? 0;
              final anterior = anteriores[k] ?? 0;
              final acumulado = v + anterior;

              totalUnidades += v;
              totalPanales += acumulado ~/ 30;
              totalSobrantes += acumulado % 30;
              final precio = Clasificacion.precios[k] ?? 0;
              final panalesAcumulados = acumulado ~/ 30;
              totalDinero += panalesAcumulados * precio;
            });

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 24,
              ),
              constraints: const BoxConstraints(maxWidth: 820),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      currentStep == 1
                          ? '1. Clasificación de Huevos'
                          : '2. Información General y Cierre',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 40,
                      height: 40,
                    ),
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: currentStep == 1
                      ? _buildFormularioPaso1(
                          dialogCtx,
                          MediaQuery.sizeOf(dialogCtx).width < 600,
                          counts,
                          anteriores,
                          totalUnidades,
                          totalPanales,
                          totalDinero,
                          setStepState,
                          initialBuenos: effectiveInitialBuenos,
                        )
                      : _buildFormularioPaso2(
                          dialogCtx,
                          consecutivoCtrl,
                          fechaCtrl,
                          horaCtrl,
                          galponSeleccionado,
                          (val) => setStepState(() => galponSeleccionado = val),
                          responsableController,
                          observacionesController,
                          totalUnidades,
                          totalSobrantes,
                          readOnlyConsecutivo: existing != null,
                          linkedProduccionId: linkedProduccionId,
                          galponesList: availableGalpones,
                        ),
                ),
              ),
              actionsPadding: const EdgeInsets.all(16),
              actions: [
                if (currentStep == 1) ...[
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () {
                      final unidadesIngresadas = counts.values.fold<int>(
                        0,
                        (total, controller) =>
                            total + (int.tryParse(controller.text.trim()) ?? 0),
                      );
                      if (unidadesIngresadas <= 0) {
                        showAppSnackBar(
                          context,
                          'Ingresa cantidades antes de continuar',
                          error: true,
                        );
                        return;
                      }
                      if (effectiveInitialBuenos != null &&
                          unidadesIngresadas > effectiveInitialBuenos) {
                        showAppSnackBar(
                          context,
                          'No puedes clasificar más huevos que los $effectiveInitialBuenos registrados en Producción.',
                          error: true,
                        );
                        return;
                      }
                      setStepState(() => currentStep = 2);
                    },
                    child: const Text(
                      'CONTINUAR →',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => setStepState(() => currentStep = 1),
                    child: const Text('← Volver'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    onPressed: () {
                      setStepState(() {
                        for (final controller in counts.values) {
                          controller.text = '0';
                        }
                        if (linkedProduccionId == null) {
                          galponSeleccionado = availableGalpones.first;
                        }
                        responsableController.text = state.session?.name ?? '';
                        observacionesController.clear();
                        currentStep = 1;
                      });
                    },
                    child: const Text('BORRAR TODO'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      if (galponSeleccionado == null ||
                          galponSeleccionado!.trim().isEmpty ||
                          responsableController.text.trim().isEmpty) {
                        showAppSnackBar(
                          context,
                          'Completa el galpón y el responsable',
                          error: true,
                        );
                        return;
                      }

                      final tipos = <String, int>{};
                      var sobrantesPendientes = 0;
                      final totalClasificado = counts.values.fold<int>(
                        0,
                        (total, controller) =>
                            total + (int.tryParse(controller.text.trim()) ?? 0),
                      );
                      if (effectiveInitialBuenos != null &&
                          totalClasificado > effectiveInitialBuenos) {
                        showAppSnackBar(
                          context,
                          'No puedes clasificar más huevos que los $effectiveInitialBuenos registrados en Producción.',
                          error: true,
                        );
                        return;
                      }
                      counts.forEach((k, v) {
                        final cantidad = int.tryParse(v.text.trim()) ?? 0;
                        tipos[k] = cantidad;
                        sobrantesPendientes +=
                            (cantidad + (anteriores[k] ?? 0)) % 30;
                      });

                      final updated = Clasificacion(
                        id: consecutivoCtrl.text.trim().isEmpty
                            ? state.nextClasificacionId()
                            : consecutivoCtrl.text.trim(),
                        fecha: fechaCtrl.text.trim(),
                        hora: horaCtrl.text.trim(),
                        galpon: galponSeleccionado!,
                        tipos: tipos,
                        sobrantesSiguiente: sobrantesPendientes,
                        responsable: responsableController.text.trim(),
                        observaciones: observacionesController.text.trim(),
                        produccionId: existing?.produccionId ?? produccionId,
                      );
                      if (existing == null) {
                        if (!state.addClasificacion(updated)) {
                          showAppSnackBar(
                            context,
                            'Esta producción ya fue clasificada.',
                            error: true,
                          );
                          return;
                        }
                      } else {
                        state.updateClasificacion(updated);
                      }

                      Navigator.of(dialogCtx).pop();
                      showAppToast(
                        context,
                        title: existing == null
                            ? '¡Registro guardado!'
                            : '¡Clasificación actualizada!',
                        message: existing == null
                            ? '¡REGISTRO EXITOSO!'
                            : 'Los cambios se guardaron correctamente.',
                      );
                    },
                    child: const Text(
                      'FINALIZAR Y GUARDAR',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
    dialogRoute.completed.whenComplete(() {
      consecutivoCtrl.dispose();
      fechaCtrl.dispose();
      horaCtrl.dispose();
      responsableController.dispose();
      observacionesController.dispose();
      for (final controller in counts.values) {
        controller.dispose();
      }
    });
    navigator.push(dialogRoute);
  }

  // WIDGET PASO 1: CONTEO DE HUEVOS
  Widget _buildFormularioPaso1(
    BuildContext context,
    bool compact,
    Map<String, TextEditingController> counts,
    Map<String, int> anteriores,
    int totalUnidades,
    int totalPanales,
    double totalDinero,
    StateSetter setStepState, {
    int? initialBuenos,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (initialBuenos != null && initialBuenos > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.egg_alt_outlined,
                  color: isDark ? AppColors.primarySoft : AppColors.emerald900,
                  size: 28,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Huevos buenos de Producción: $initialBuenos uds',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Clasificados en la tabla: $totalUnidades uds · ${totalUnidades == initialBuenos ? "¡Total exacto completado!" : (totalUnidades < initialBuenos ? "Pendientes por clasificar: ${initialBuenos - totalUnidades}" : "Excedente: ${totalUnidades - initialBuenos}")}',
                        style: TextStyle(
                          fontSize: 12,
                          color: totalUnidades == initialBuenos
                              ? AppColors.success
                              : (totalUnidades > initialBuenos
                                    ? AppColors.danger
                                    : AppColors.textMuted),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (compact)
          Column(
            children: [
              for (final tipo in Clasificacion.tipoKeys)
                _buildCompactClassificationRow(
                  context,
                  tipo,
                  counts[tipo]!,
                  anteriores[tipo] ?? 0,
                  setStepState,
                ),
            ],
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 720,
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.2),
                  1: FlexColumnWidth(1.5),
                  2: FlexColumnWidth(2.0),
                  3: FlexColumnWidth(1.2),
                  4: FlexColumnWidth(1.5),
                  5: FlexColumnWidth(1.8),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: theme.dividerColor),
                      ),
                    ),
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'TIPO',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'HOY (UDS)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'PANALES (CONVERSION)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'ANTERIOR',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'ACUMULADO + ANTERIOR',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'PRECIO (PANAL)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  for (final k in Clasificacion.tipoKeys) ...[
                    TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            k,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: TextField(
                            controller: counts[k],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                            ),
                            onChanged: (_) => setStepState(() {}),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(4),
                          child: _buildPanalesBadge(
                            context,
                            int.tryParse(counts[k]!.text.trim()) ?? 0,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '${anteriores[k] ?? 0}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '${(int.tryParse(counts[k]!.text.trim()) ?? 0) + (anteriores[k] ?? 0)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            Formatters.currency(Clasificacion.precios[k] ?? 0),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceAround,
            spacing: 12,
            runSpacing: 10,
            children: [
              Column(
                children: [
                  const Text(
                    'UNIDADES TOTALES',
                    style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                  Text(
                    '$totalUnidades uds',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text(
                    'PANALES TOTALES',
                    style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                  Text(
                    '$totalPanales ${totalPanales == 1 ? 'panal' : 'panales'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text(
                    'VALOR TOTAL',
                    style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                  Text(
                    Formatters.currency(totalDinero),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.success,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // WIDGET PASO 2: INFORMACIÓN GENERAL
  Widget _buildFormularioPaso2(
    BuildContext context,
    TextEditingController consecutivo,
    TextEditingController fecha,
    TextEditingController hora,
    String? galponSeleccionado,
    ValueChanged<String?> onGalponChanged,
    TextEditingController responsable,
    TextEditingController observaciones,
    int totalUnidades,
    int totalSobrantes, {
    List<String>? galponesList,
    bool readOnlyConsecutivo = false,
    String? linkedProduccionId,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveGalpones = galponesList ?? AppState.instance.galpones;
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (linkedProduccionId != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _linkedBadge(linkedProduccionId),
          ),
        _responsivePair(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('CONSECUTIVO'),
              TextField(
                controller: consecutivo,
                readOnly: readOnlyConsecutivo,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('FECHA'),
              AppDateField(controller: fecha),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _responsivePair(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('HORA'),
              AppTimeField(controller: hora),
            ],
          ),
          const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
        _responsivePair(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('GALPÓN', required: true),
              DropdownButtonFormField<String>(
                initialValue: galponSeleccionado,
                decoration: const InputDecoration(hintText: 'Ej: Galpón 1'),
                items: effectiveGalpones.map((g) {
                  return DropdownMenuItem(value: g, child: Text(g));
                }).toList(),
                onChanged: linkedProduccionId != null ? null : onGalponChanged,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('RESPONSABLE', required: true),
              TextField(
                controller: responsable,
                decoration: const InputDecoration(hintText: 'Nombre Completo'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PRODUCCIÓN ACTUAL:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Se ingresaron $totalUnidades uds',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(
                    alpha: isDark ? 0.14 : 0.1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.warning.withValues(
                      alpha: isDark ? 0.45 : 0.3,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📦 INVENTARIO DE UNIDADES SOBRANTES:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFFFCD34D)
                            : Colors.amber.shade900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Quedan $totalSobrantes unidades sueltas que no completaron panal de 30 y se acumularán automáticamente para el siguiente registro.',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? const Color(0xFFFCD34D)
                            : Colors.amber.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('OBSERVACIONES'),
            TextField(controller: observaciones, maxLines: 3),
          ],
        ),
      ],
    );
  }

  // ACCIÓN DE TRANSFERENCIA A FINANZAS
  void _mandarAFinanzas(BuildContext context, Clasificacion reg) {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.finanzas,
      arguments: {
        'soloIngresos': true,
        'clasificacionId': reg.id,
        'concepto': 'Venta de huevos',
        'monto': reg.totalDinero,
        'galpon': reg.galpon,
      },
    );
    showAppToast(
      context,
      title: '¡Clasificación lista!',
      message:
          'Revisa y guarda el ingreso de ${Formatters.currency(reg.totalDinero)} en Finanzas.',
    );
  }

  void _confirmarEliminado(BuildContext context, AppState state, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar registro?'),
        content: Text(
          '¿Estás seguro de eliminar el registro $id permanentemente?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              state.removeClasificacion(id);
              Navigator.of(ctx).pop();
              showAppToast(
                context,
                title: '¡Registro eliminado!',
                message: 'El registro $id ha sido eliminado correctamente.',
                isDelete: true,
              );
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  // BADGE DE CONVERSIÓN DE PANALES
  Widget _buildCompactClassificationRow(
    BuildContext context,
    String tipo,
    TextEditingController controller,
    int anterior,
    StateSetter setStepState,
  ) {
    final theme = Theme.of(context);
    final unidades = int.tryParse(controller.text.trim()) ?? 0;
    final acumulado = unidades + anterior;
    final precio = Clasificacion.precios[tipo] ?? 0;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tipo $tipo',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              _buildPanalesBadge(context, unidades),
            ],
          ),
          const SizedBox(height: 8),
          const FieldLabel('HOY (UDS)'),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            onChanged: (_) => setStepState(() {}),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              Text('Anterior: $anterior'),
              Text('Acumulado: $acumulado'),
              Text('Precio/panal: ${Formatters.currency(precio)}'),
            ],
          ),
        ],
      ),
    );
  }

  // BADGE DE CONVERSIÓN DE PANALES
  Widget _buildPanalesBadge(BuildContext context, int unidades) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panales = unidades ~/ 30;
    final residuo = unidades % 30;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.primary.withValues(alpha: 0.16)
                : Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : Colors.green.shade200,
            ),
          ),
          child: Text(
            '$panales ${panales == 1 ? 'panal' : 'panales'}',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.primarySoft : Colors.green.shade800,
            ),
          ),
        ),
        Text(
          '+$residuo uds para mañana',
          style: TextStyle(
            fontSize: 9,
            color: isDark ? AppColors.primarySoft : Colors.green.shade700,
          ),
        ),
      ],
    );
  }

  String _formatearPanalesClasificacion(Clasificacion clasificacion) {
    final panales = clasificacion.totalPanales;
    final sobrantes = clasificacion.sobrantesSiguiente;
    if (panales == 0) return '$sobrantes uds';
    final textoPanales = '$panales ${panales == 1 ? 'panal' : 'panales'}';
    if (sobrantes == 0) return textoPanales;
    return '$textoPanales y $sobrantes uds';
  }

  Widget _responsivePair(BuildContext context, Widget first, Widget second) {
    return MediaQuery.sizeOf(context).width < 600
        ? Column(children: [first, const SizedBox(height: 12), second])
        : Row(
            children: [
              Expanded(child: first),
              const SizedBox(width: 12),
              Expanded(child: second),
            ],
          );
  }
}
