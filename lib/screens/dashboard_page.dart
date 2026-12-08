import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/i18n.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance..ensureSeeded();
    final name = state.session?.name ?? 'Instructor Líder';

    return AppShell(
      currentRoute: AppRoutes.dashboard,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _WelcomeCard(name: name),
            const SizedBox(height: 24),
            _buildStats(state),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 980) {
                  return Column(
                    children: [
                      _RecentReports(state: state),
                      const SizedBox(height: 24),
                      _RecentActivity(state: state),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _RecentReports(state: state)),
                    const SizedBox(width: 24),
                    Expanded(child: _RecentActivity(state: state)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(AppState state) {
    final stats = [
      (
        'Usuarios Activos',
        '${state.usuariosActivos}',
        '+${state.usuariosInhabilitados == 0 ? 0 : 12}%',
        true,
      ),
      ('Reportes Semanales'.tr, '${state.reportesSemanales}', '-5%', false),
      ('Alertas de Alimento'.tr, '${state.alertasAlimento}', '+1%', true),
      ('Salud del Sistema'.tr, '${state.saludSistema}%', '0%', true),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 360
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
              ? 2.8
              : columns == 2
              ? 1.65
              : 2.1,
          children: [
            for (final s in stats)
              StatCard(label: s.$1, value: s.$2, change: s.$3, positive: s.$4),
          ],
        );
      },
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${_greeting(now.hour).tr}$name',
                  style:
                      (MediaQuery.sizeOf(context).width < 600
                              ? Theme.of(context).textTheme.titleLarge
                              : Theme.of(context).textTheme.headlineMedium)
                          ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 8, color: AppColors.success),
                    const SizedBox(width: 6),
                    Text(
                      'En línea'.tr,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Bienvenido al sistema de gestión avícola AVISENA. Desde aquí podrás administrar la producción, monitorear la salud de las aves, registrar eventos importantes y consultar reportes de la granja.'
                .tr,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatWelcomeDate(now, AppState.instance.languageCode),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _greeting(int hour) {
    if (hour < 5 || hour >= 19) return 'Buenas noches, ';
    if (hour < 12) return 'Buenos días, ';
    return 'Buenas tardes, ';
  }

  String _formatWelcomeDate(DateTime date, String languageCode) {
    const weekdays = {
      'es': [
        'lunes',
        'martes',
        'miércoles',
        'jueves',
        'viernes',
        'sábado',
        'domingo',
      ],
      'en': [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ],
      'pt': [
        'segunda-feira',
        'terça-feira',
        'quarta-feira',
        'quinta-feira',
        'sexta-feira',
        'sábado',
        'domingo',
      ],
    };
    const months = {
      'es': [
        'enero',
        'febrero',
        'marzo',
        'abril',
        'mayo',
        'junio',
        'julio',
        'agosto',
        'septiembre',
        'octubre',
        'noviembre',
        'diciembre',
      ],
      'en': [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ],
      'pt': [
        'janeiro',
        'fevereiro',
        'março',
        'abril',
        'maio',
        'junho',
        'julho',
        'agosto',
        'setembro',
        'outubro',
        'novembro',
        'dezembro',
      ],
    };
    final weekdayNames = weekdays[languageCode] ?? weekdays['es']!;
    final monthNames = months[languageCode] ?? months['es']!;
    final weekday = weekdayNames[date.weekday - 1];
    final month = monthNames[date.month - 1];

    if (languageCode == 'en') {
      return '$weekday, $month ${date.day}, ${date.year}';
    }

    final capitalizedWeekday =
        '${weekday[0].toUpperCase()}${weekday.substring(1)}';
    return '$capitalizedWeekday, ${date.day} de $month de ${date.year}';
  }
}

class _RecentReports extends StatelessWidget {
  const _RecentReports({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final rows = _buildRows(state);

    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 4,
              children: [
                Text(
                  'Reportes Recientes'.tr,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.reportes,
                  ),
                  child: Text('Ver todos'.tr),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (rows.isEmpty)
            EmptyState(
              icon: Icons.description_outlined,
              message: 'Aún no hay reportes registrados.'.tr,
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text('ID'.tr)),
                  DataColumn(label: Text('TIPO'.tr)),
                  DataColumn(label: Text('USUARIO'.tr)),
                  DataColumn(label: Text('FECHA'.tr)),
                  DataColumn(label: Text('ESTADO'.tr)),
                ],
                rows: rows,
              ),
            ),
        ],
      ),
    );
  }

  List<DataRow> _buildRows(AppState state) {
    final rows = <DataRow>[];

    for (var i = 0; i < state.producciones.length && i < 2; i++) {
      final p = state.producciones[i];
      rows.add(_row(p.id, 'Producción', p.trabajador, p.fecha, true));
    }
    for (var i = 0; i < state.clasificaciones.length && rows.length < 4; i++) {
      final c = state.clasificaciones[i];
      rows.add(_row(c.id, 'Clasificación', c.responsable, c.fecha, true));
    }
    for (var i = 0; i < state.mortalidades.length && rows.length < 5; i++) {
      final m = state.mortalidades[i];
      rows.add(_row(m.id, 'Mortalidad', m.galpon, m.fecha, false));
    }
    return rows;
  }

  DataRow _row(String id, String type, String user, String date, bool done) {
    return DataRow(
      cells: [
        DataCell(Text(id, style: const TextStyle(fontWeight: FontWeight.w700))),
        DataCell(Text(type.tr)),
        DataCell(
          Text(user, style: const TextStyle(color: AppColors.textMuted)),
        ),
        DataCell(
          Text(date, style: const TextStyle(color: AppColors.textMuted)),
        ),
        DataCell(
          StatusChip(
            label: (done ? 'Completado' : 'Pendiente').tr,
            color: done ? AppColors.success : AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final items = state.notificaciones.take(4).toList();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Actividad Reciente'.tr,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 20),
          if (items.isEmpty)
            Text('Sin actividad reciente.'.tr)
          else
            ...items.map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () {
                    if (!n.leida) state.markNotificationRead(n.id);
                    Navigator.pushReplacementNamed(
                      context,
                      n.route ?? AppRoutes.notificaciones,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color:
                                (n.critica
                                        ? AppColors.danger
                                        : AppColors.success)
                                    .withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _iconFor(n.tipo),
                            size: 16,
                            color: n.critica
                                ? AppColors.danger
                                : AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.titulo,
                                style: TextStyle(
                                  fontWeight: n.leida
                                      ? FontWeight.w600
                                      : FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${n.effectiveModule} · ${n.fecha}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!n.leida)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.notificaciones,
              ),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
              ),
              child: const Text('Ver bitácora completa'),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String tipo) {
    switch (tipo) {
      case 'Mortalidad':
        return Icons.heart_broken_outlined;
      case 'Morbilidad':
        return Icons.monitor_heart_outlined;
      case 'Tratamiento':
        return Icons.medication_outlined;
      case 'Lotes':
        return Icons.inventory_2_outlined;
      case 'Finanzas':
        return Icons.attach_money_outlined;
      case 'Inventario':
        return Icons.warehouse_outlined;
      case 'Ambiente':
        return Icons.thermostat;
      case 'Producción':
      default:
        return Icons.trending_up;
    }
  }
}
