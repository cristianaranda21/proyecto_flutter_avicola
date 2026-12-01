import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

const List<String> _afectaciones = ['Baja', 'Media', 'Alta'];

class MorbilidadPage extends StatelessWidget {
  const MorbilidadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance..ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.morbilidad,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Registro de Morbilidad y Causas',
              subtitle: 'Control y seguimiento de síntomas en aves.',
              action: LayoutBuilder(
                builder: (context, constraints) => SizedBox(
                  width: constraints.maxWidth < 460 ? double.infinity : null,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddDialog(context),
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Agregar Nueva Morbilidad'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _historial(context, state),
          ],
        ),
      ),
    );
  }

  Widget _historial(BuildContext context, AppState state) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Historial de Morbilidad',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          const Divider(height: 1),
          if (state.morbilidades.isEmpty)
            const EmptyState(
              icon: Icons.medical_information_outlined,
              message: 'No se encontraron registros de morbilidad.',
            )
          else if (MediaQuery.sizeOf(context).width < 700)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final m in state.morbilidades)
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
                                    m.lote,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                _afectacionChip(m.afectacion),
                              ],
                            ),
                            Text(
                              '${m.fecha}${m.hora.isEmpty ? '' : ' · ${m.hora}'} · ${m.responsable}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              m.sintomas,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text('Acción: ${m.accion}'),
                            Text('Tratamiento: ${m.tratamiento}'),
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.danger,
                                ),
                                onPressed: () =>
                                    _eliminarMorbilidad(context, state, m),
                              ),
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
                  DataColumn(label: Text('LOTE')),
                  DataColumn(label: Text('SÍNTOMAS')),
                  DataColumn(label: Text('AFECTACIÓN')),
                  DataColumn(label: Text('ACCIÓN')),
                  DataColumn(label: Text('RESPONSABLE')),
                  DataColumn(label: Text('TRATAMIENTO')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                rows: [
                  for (final m in state.morbilidades)
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            m.hora.isEmpty ? m.fecha : '${m.fecha} · ${m.hora}',
                          ),
                        ),
                        DataCell(
                          Text(
                            m.lote,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        DataCell(Text(m.sintomas)),
                        DataCell(_afectacionChip(m.afectacion)),
                        DataCell(Text(m.accion)),
                        DataCell(Text(m.responsable)),
                        DataCell(Text(m.tratamiento)),
                        DataCell(
                          IconButton(
                            tooltip: 'Eliminar',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            onPressed: () =>
                                _eliminarMorbilidad(context, state, m),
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

  Future<void> _eliminarMorbilidad(
    BuildContext context,
    AppState state,
    Morbilidad m,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar morbilidad',
      message: '¿Estás seguro de eliminar el registro de morbilidad ${m.id}?',
    );
    if (ok) {
      state.removeMorbilidad(m.id);
      if (context.mounted) {
        showAppToast(
          context,
          title: '¡Registro eliminado!',
          message: 'El registro de morbilidad se ha eliminado correctamente.',
          isDelete: true,
        );
      }
    }
  }

  Widget _afectacionChip(String afectacion) {
    final color = switch (afectacion) {
      'Alta' => AppColors.danger,
      'Media' => AppColors.warning,
      _ => AppColors.success,
    };
    return StatusChip(label: afectacion, color: color);
  }

  void _showAddDialog(BuildContext context) {
    final state = AppState.instance;

    final fechaController = TextEditingController(text: Formatters.today());
    final horaController = TextEditingController(text: Formatters.nowTime());

    final lote = TextEditingController(text: 'Lote 2026-A');
    final sintomas = TextEditingController();
    final accion = TextEditingController();
    final responsable = TextEditingController(text: state.session?.name ?? '');
    final tratamiento = TextEditingController(text: 'Ninguno');
    String afectacion = _afectaciones.first;

    final navigator = Navigator.of(context, rootNavigator: true);
    final dialogRoute = DialogRoute<void>(
      context: context,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Agregar Nueva Morbilidad'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _responsivePair(
                    ctx,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Responsable'),
                        TextField(
                          controller: responsable,
                          decoration: const InputDecoration(
                            hintText: 'Nombre del técnico',
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Fecha de Reporte', required: true),
                        AppDateField(controller: fechaController),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _responsivePair(
                    ctx,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Hora del reporte', required: true),
                        AppTimeField(controller: horaController),
                      ],
                    ),
                    const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 14),

                  const FieldLabel('Lote', required: true),
                  TextField(controller: lote),
                  const SizedBox(height: 14),

                  const FieldLabel('Afectación'),
                  DropdownButtonFormField<String>(
                    initialValue: afectacion,
                    items: [
                      for (final a in _afectaciones)
                        DropdownMenuItem(value: a, child: Text(a)),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => afectacion = v ?? afectacion),
                  ),
                  const SizedBox(height: 14),

                  const FieldLabel('Síntomas reportados', required: true),
                  TextField(
                    controller: sintomas,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Describe los síntomas observados...',
                    ),
                  ),
                  const SizedBox(height: 14),

                  _responsivePair(
                    ctx,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Acción tomada'),
                        TextField(controller: accion),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Tratamiento'),
                        TextField(controller: tratamiento),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (lote.text.trim().isEmpty || sintomas.text.trim().isEmpty) {
                  showAppSnackBar(
                    context,
                    lote.text.trim().isEmpty
                        ? 'El lote es obligatorio'
                        : 'Describe los síntomas observados',
                    error: true,
                  );
                  return;
                }

                state.addMorbilidad(
                  Morbilidad(
                    id: state.nextMorbilidadId(),
                    fecha: fechaController.text.trim(),
                    hora: horaController.text.trim(),
                    lote: lote.text.trim(),
                    sintomas: sintomas.text.trim(),
                    afectacion: afectacion,
                    accion: accion.text.trim(),
                    responsable: responsable.text.trim(),
                    tratamiento: tratamiento.text.trim(),
                  ),
                );

                Navigator.of(dialogContext).pop();
                showAppToast(
                  context,
                  title: '¡Registro guardado!',
                  message: 'Registro de morbilidad guardado',
                );
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    dialogRoute.completed.whenComplete(() {
      fechaController.dispose();
      horaController.dispose();
      lote.dispose();
      sintomas.dispose();
      accion.dispose();
      responsable.dispose();
      tratamiento.dispose();
    });
    navigator.push(dialogRoute);
  }

  Widget _responsivePair(BuildContext context, Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 520
          ? Column(children: [first, const SizedBox(height: 12), second])
          : Row(
              children: [
                Expanded(child: first),
                const SizedBox(width: 14),
                Expanded(child: second),
              ],
            ),
    );
  }
}
