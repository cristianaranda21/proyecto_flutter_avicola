import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

// 1. Modificados los tipos y eliminada la palabra 'Oral' de las vías
const List<String> _tipos = [
  'Antibiótico',
  'Vitamínico',
  'Desparasitante',
  'Vacuna',
  'Anticoccidial',
  'Electrolitos',
];
const List<String> _vias = [
  'Agua',
  'Alimento',
  'Inyectable',
  'Tópica',
  'Aspersión',
];
const List<String> _estados = ['Activo', 'Finalizado', 'Suspendido'];

class TratamientoPage extends StatelessWidget {
  const TratamientoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance..ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.tratamiento,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Gestión de Tratamientos',
              subtitle: 'Registro y seguimiento de tratamientos aplicados.',
              action: LayoutBuilder(
                builder: (context, constraints) => SizedBox(
                  width: constraints.maxWidth < 460 ? double.infinity : null,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddDialog(context),
                    icon: const Icon(Icons.add_box_outlined, size: 18),
                    label: const Text('Agregar Nuevo Tratamiento'),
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
              'Historial de Tratamientos',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          const Divider(height: 1),
          if (state.tratamientos.isEmpty)
            const EmptyState(
              icon: Icons.medication_outlined,
              message: 'No hay tratamientos registrados aún',
            )
          else if (MediaQuery.sizeOf(context).width < 700)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final t in state.tratamientos)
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
                                    t.medicamento,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                _estadoChip(t.estado),
                              ],
                            ),
                            Text(
                              '${t.tipo} · ${t.ubicacion} · ${t.via}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${t.inicio}${t.hora.isEmpty ? '' : ' · ${t.hora}'} · ${t.duracion}',
                            ),
                            Text('Diagnóstico: ${t.diagnostico}'),
                            Text('Responsable: ${t.responsable}'),
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.danger,
                                ),
                                onPressed: () =>
                                    _eliminarTratamiento(context, state, t),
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
                  DataColumn(label: Text('MEDICAMENTO')),
                  DataColumn(label: Text('TIPO')),
                  DataColumn(label: Text('UBICACIÓN')),
                  DataColumn(label: Text('VÍA')),
                  DataColumn(
                    label: Text('FECHA APLICACIÓN'),
                  ), // Columna de fecha
                  DataColumn(label: Text('DURACIÓN')),
                  DataColumn(label: Text('DIAGNÓSTICO')),
                  DataColumn(label: Text('RESPONSABLE')),
                  DataColumn(label: Text('ESTADO')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                rows: [
                  for (final t in state.tratamientos)
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            t.medicamento,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        DataCell(Text(t.tipo)),
                        DataCell(Text(t.ubicacion)),
                        DataCell(Text(t.via)),
                        DataCell(
                          Text(
                            t.hora.isEmpty
                                ? t.inicio
                                : '${t.inicio} · ${t.hora}',
                          ),
                        ), // Muestra la fecha de inicio/tratamiento
                        DataCell(Text(t.duracion)),
                        DataCell(Text(t.diagnostico)),
                        DataCell(Text(t.responsable)),
                        DataCell(_estadoChip(t.estado)),
                        DataCell(
                          IconButton(
                            tooltip: 'Eliminar',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            onPressed: () =>
                                _eliminarTratamiento(context, state, t),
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

  Future<void> _eliminarTratamiento(
    BuildContext context,
    AppState state,
    Tratamiento t,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar tratamiento',
      message:
          '¿Estás seguro de eliminar el tratamiento ${t.id} (${t.medicamento})?',
    );
    if (ok) {
      state.removeTratamiento(t.id);
      if (context.mounted) {
        showAppToast(
          context,
          title: '¡Registro eliminado!',
          message: 'El tratamiento se ha eliminado correctamente.',
          isDelete: true,
        );
      }
    }
  }

  Widget _estadoChip(String estado) {
    final color = switch (estado) {
      'Activo' => AppColors.success,
      'Suspendido' => AppColors.warning,
      _ => AppColors.textMuted,
    };
    return StatusChip(label: estado, color: color);
  }

  void _showAddDialog(BuildContext context) {
    final state = AppState.instance;
    final medicamento = TextEditingController();
    final ubicacion = TextEditingController(
      text: state.galpones.isNotEmpty ? state.galpones.first : '',
    );
    final fechaTratamiento = TextEditingController(
      text: Formatters.today(),
    ); // Controlador para la fecha
    final horaTratamiento = TextEditingController(text: Formatters.nowTime());
    final duracion = TextEditingController(text: '5 días');
    final diagnostico = TextEditingController();
    final responsable = TextEditingController(text: state.session?.name ?? '');
    String tipo = _tipos.first;
    String via = _vias.first;
    String estado = _estados.first;

    showFormDialog(
      context,
      title: 'Agregar Nuevo Tratamiento',
      maxWidth: 720,
      child: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Medicamento', required: true),
            TextField(controller: medicamento),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Tipo'),
                  DropdownButtonFormField<String>(
                    initialValue: tipo,
                    isExpanded: true,
                    items: [
                      for (final t in _tipos)
                        DropdownMenuItem(value: t, child: Text(t)),
                    ],
                    onChanged: (v) => setDialogState(() => tipo = v ?? tipo),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Vía de administración'),
                  DropdownButtonFormField<String>(
                    initialValue: via,
                    isExpanded: true,
                    items: [
                      for (final v in _vias)
                        DropdownMenuItem(value: v, child: Text(v)),
                    ],
                    onChanged: (x) => setDialogState(() => via = x ?? via),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Ubicación'),
                  TextField(controller: ubicacion),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel(
                    'Fecha de Tratamiento',
                    required: true,
                  ), // Campo de fecha
                  AppDateField(controller: fechaTratamiento),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Hora de aplicación', required: true),
                  AppTimeField(controller: horaTratamiento),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Duración'),
                  TextField(controller: duracion),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Estado'),
            DropdownButtonFormField<String>(
              initialValue: estado,
              isExpanded: true,
              items: [
                for (final e in _estados)
                  DropdownMenuItem(value: e, child: Text(e)),
              ],
              onChanged: (v) => setDialogState(() => estado = v ?? estado),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Morbilidad / Diagnóstico'),
            TextField(controller: diagnostico),
            const SizedBox(height: 14),
            const FieldLabel('Responsable'),
            TextField(controller: responsable),
          ],
        ),
      ),
      onSave: () {
        if (medicamento.text.trim().isEmpty) {
          showAppSnackBar(
            context,
            'El medicamento es obligatorio',
            error: true,
          );
          return;
        }
        state.addTratamiento(
          Tratamiento(
            id: state.nextTratamientoId(),
            medicamento: medicamento.text.trim(),
            tipo: tipo,
            ubicacion: ubicacion.text.trim(),
            via: via,
            inicio: fechaTratamiento.text.trim().isNotEmpty
                ? fechaTratamiento.text.trim()
                : Formatters.today(), // Guarda la fecha ingresada
            duracion: duracion.text.trim(),
            diagnostico: diagnostico.text.trim(),
            responsable: responsable.text.trim(),
            estado: estado,
            hora: horaTratamiento.text.trim(),
          ),
        );
        showAppToast(
          context,
          title: '¡Registro guardado!',
          message: 'El tratamiento se ha registrado correctamente.',
        );
      },
    );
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
