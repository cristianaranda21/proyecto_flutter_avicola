import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

const List<String> _causas = [
  'Enfermedad',
  'Estrés térmico',
  'Accidente',
  'Depredador',
  'Causa desconocida',
];

const List<String> _disposiciones = [
  'Incineración',
  'Compostaje',
  'Fosa sanitaria',
  'Entrega a gestor',
];

class MortalidadPage extends StatelessWidget {
  const MortalidadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance..ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.mortalidad,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Mortalidad de las aves',
              subtitle:
                  'Registra y gestiona organizadamente los datos relacionados con la mortalidad de las aves, dentro de tu unidad avícola.',
              action: LayoutBuilder(
                builder: (context, constraints) => SizedBox(
                  width: constraints.maxWidth < 460 ? double.infinity : null,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddDialog(context),
                    icon: const Icon(Icons.add_box_outlined, size: 18),
                    label: const Text('Nuevo Registro'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _historial(context, state),
            const SizedBox(height: 24),
            _stats(state),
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
              'Historial de Mortalidad',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          const Divider(height: 1),
          if (state.mortalidades.isEmpty)
            const EmptyState(
              icon: Icons.heart_broken_outlined,
              message: 'No hay registros de mortalidad.',
            )
          else if (MediaQuery.sizeOf(context).width < 700)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final m in state.mortalidades)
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
                                    m.galpon,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${m.cantidad} aves',
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${m.fecha}${m.hora.isEmpty ? '' : ' · ${m.hora}'} · ${m.edadSemanas} sem.',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Causa: ${m.causa}'),
                            Text('Necropsia: ${m.necropsia}'),
                            Text('Disposición: ${m.disposicion}'),
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.danger,
                                ),
                                onPressed: () =>
                                    _eliminarMortalidad(context, state, m),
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
                  DataColumn(label: Text('GALPÓN')),
                  DataColumn(label: Text('CANTIDAD')),
                  DataColumn(label: Text('EDAD')),
                  DataColumn(label: Text('CAUSA')),
                  DataColumn(label: Text('NECROPSIA')),
                  DataColumn(label: Text('DISPOSICIÓN')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                rows: [
                  for (final m in state.mortalidades)
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            m.hora.isEmpty ? m.fecha : '${m.fecha} · ${m.hora}',
                          ),
                        ),
                        DataCell(
                          Text(
                            m.galpon,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        DataCell(Text('${m.cantidad}')),
                        DataCell(Text('${m.edadSemanas} sem')),
                        DataCell(Text(m.causa)),
                        DataCell(Text(m.necropsia)),
                        DataCell(Text(m.disposicion)),
                        DataCell(
                          IconButton(
                            tooltip: 'Eliminar',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            onPressed: () =>
                                _eliminarMortalidad(context, state, m),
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

  Future<void> _eliminarMortalidad(
    BuildContext context,
    AppState state,
    Mortalidad m,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar mortalidad',
      message:
          '¿Estás seguro de eliminar el registro de mortalidad ${m.id} (${m.galpon})?',
    );
    if (ok) {
      state.removeMortalidad(m.id);
      if (context.mounted) {
        showAppToast(
          context,
          title: '¡Registro eliminado!',
          message: 'El registro de mortalidad se ha eliminado correctamente.',
          isDelete: true,
        );
      }
    }
  }

  Widget _stats(AppState state) {
    final cards = [
      (
        'Mortalidad Total Mensual',
        '${state.mortalidadTotalMes}',
        Icons.trending_up,
        AppColors.info,
      ),
      (
        'Causa Principal',
        state.causaPrincipalMortalidad,
        Icons.analytics_outlined,
        AppColors.warning,
      ),
      (
        'Actas Generadas',
        '${state.mortalidades.length}',
        Icons.task_alt,
        AppColors.success,
      ),
      (
        'Tasa de Mortalidad',
        '${state.tasaMortalidad.toStringAsFixed(1)}%',
        Icons.warning_amber_outlined,
        AppColors.danger,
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
          childAspectRatio: columns == 1 ? 2.8 : 1.8,
          children: [
            for (final c in cards)
              StatCard(label: c.$1, value: c.$2, icon: c.$3),
          ],
        );
      },
    );
  }

  void _showAddDialog(BuildContext context) {
    final state = AppState.instance;
    String galpon = state.galpones.first;
    final fecha = TextEditingController(text: Formatters.today());
    final hora = TextEditingController(text: Formatters.nowTime());
    final cantidad = TextEditingController();
    final edad = TextEditingController(text: '22');
    final necropsia = TextEditingController(text: 'No realizada');
    String causa = _causas.first;
    String disposicion = _disposiciones.first;

    showFormDialog(
      context,
      title: 'Nuevo Registro de Mortalidad',
      child: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Galpón', required: true),
            DropdownButtonFormField<String>(
              initialValue: galpon,
              isExpanded: true,
              items: [
                for (final value in state.galpones)
                  DropdownMenuItem(value: value, child: Text(value)),
              ],
              onChanged: (value) =>
                  setDialogState(() => galpon = value ?? galpon),
            ),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Fecha del registro', required: true),
                  AppDateField(controller: fecha),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Hora del registro', required: true),
                  AppTimeField(controller: hora),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Cantidad de aves', required: true),
                  TextField(
                    controller: cantidad,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Edad en semanas'),
                  TextField(
                    controller: edad,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Causa'),
            DropdownButtonFormField<String>(
              initialValue: causa,
              isExpanded: true,
              items: [
                for (final c in _causas)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setDialogState(() => causa = v ?? causa),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Necropsia'),
            TextField(controller: necropsia),
            const SizedBox(height: 14),
            const FieldLabel('Disposición final'),
            DropdownButtonFormField<String>(
              initialValue: disposicion,
              isExpanded: true,
              items: [
                for (final d in _disposiciones)
                  DropdownMenuItem(value: d, child: Text(d)),
              ],
              onChanged: (v) =>
                  setDialogState(() => disposicion = v ?? disposicion),
            ),
          ],
        ),
      ),
      onSave: () {
        final c = int.tryParse(cantidad.text.trim()) ?? 0;
        if (c <= 0) {
          showAppSnackBar(context, 'Ingresa una cantidad válida', error: true);
          return;
        }
        state.addMortalidad(
          Mortalidad(
            id: state.nextMortalidadId(),
            fecha: fecha.text.trim(),
            hora: hora.text.trim(),
            galpon: galpon,
            cantidad: c,
            edadSemanas: int.tryParse(edad.text.trim()) ?? 0,
            causa: causa,
            necropsia: necropsia.text.trim(),
            disposicion: disposicion,
          ),
        );
        showAppToast(
          context,
          title: '¡Registro guardado!',
          message: 'El registro de mortalidad se ha guardado correctamente.',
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
