import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  static const String _allModules = 'Todos';

  int _tab = 0; // 0 = Todas, 1 = No leídas, 2 = Críticas
  String _moduleFilter = _allModules;
  final TextEditingController _searchController = TextEditingController();

  AppState get _state => AppState.instance;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _moduleOptions {
    final modules = <String>{
      'Producción',
      'Mortalidad',
      'Morbilidad',
      'Tratamiento',
      'Lotes',
      'Finanzas',
      'Inventario',
      'Ambiente',
    };
    for (final n in _state.notificaciones) {
      modules.add(n.effectiveModule);
    }
    return [_allModules, ...modules];
  }

  List<AppNotification> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _state.notificaciones.where((n) {
      if (_tab == 1 && n.leida) return false;
      if (_tab == 2 && !n.critica) return false;
      if (_moduleFilter != _allModules &&
          n.effectiveModule.toLowerCase() != _moduleFilter.toLowerCase() &&
          n.tipo.toLowerCase() != _moduleFilter.toLowerCase()) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${n.titulo} ${n.detalle} ${n.tipo} ${n.effectiveModule}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    _state.ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.notificaciones,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          final galponLabel = _state.galpones.join(' y ');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Centro de Notificaciones'.tr,
                subtitle:
                    'Sincronizado con $galponLabel · ${_state.serverStatusLabel}.',
                action: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 460;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (_state.readNotifications > 0)
                          SizedBox(
                            width: compact ? double.infinity : null,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final removed = _state.clearReadNotifications();
                                showAppToast(
                                  context,
                                  title: 'Notificaciones limpiadas',
                                  message:
                                      'Se eliminaron $removed notificaciones leídas.',
                                  isDelete: true,
                                );
                              },
                              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                              label: Text('Limpiar leídas'.tr),
                            ),
                          ),
                        SizedBox(
                          width: compact ? double.infinity : null,
                          child: OutlinedButton.icon(
                            onPressed: _state.unreadNotifications == 0
                                ? null
                                : () {
                                    _state.markAllNotificationsRead();
                                    showAppSnackBar(
                                      context,
                                      'Todas las notificaciones marcadas como leídas',
                                    );
                                  },
                            icon: const Icon(Icons.done_all, size: 18),
                            label: Text('Marcar todo como leído'.tr),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              _filtersAndTabs(),
              const SizedBox(height: 16),
              _table(),
              const SizedBox(height: 24),
              _footerStatus(),
            ],
          );
        },
      ),
    );
  }

  Widget _filtersAndTabs() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tabs = [
      ('Todas'.tr, _state.notificaciones.length),
      ('No leídas'.tr, _state.unreadNotifications),
      ('Críticas'.tr, _state.criticalNotifications),
    ];
    final modules = _moduleOptions;
    final selectedModule =
        modules.contains(_moduleFilter) ? _moduleFilter : _allModules;

    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 640;
              final searchField = TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar por título, detalle o módulo...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                ),
              );
              final moduleDropdown = DropdownButtonFormField<String>(
                initialValue: selectedModule,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Módulo',
                  prefixIcon: Icon(Icons.category_outlined, size: 18),
                ),
                items: [
                  for (final m in modules)
                    DropdownMenuItem(
                      value: m,
                      child: Text(m == _allModules ? 'Todos los módulos' : m),
                    ),
                ],
                onChanged: (value) {
                  setState(() => _moduleFilter = value ?? _allModules);
                },
              );

              if (wide) {
                return Row(
                  children: [
                    Expanded(flex: 2, child: searchField),
                    const SizedBox(width: 12),
                    Expanded(child: moduleDropdown),
                  ],
                );
              }
              return Column(
                children: [
                  searchField,
                  const SizedBox(height: 12),
                  moduleDropdown,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < tabs.length; i++)
                ChoiceChip(
                  label: Text('${tabs[i].$1} (${tabs[i].$2})'),
                  selected: _tab == i,
                  onSelected: (_) => setState(() => _tab = i),
                  selectedColor: AppColors.primary.withValues(alpha: 0.18),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _tab == i
                        ? (isDark ? AppColors.primarySoft : AppColors.emerald900)
                        : theme.textTheme.bodySmall?.color,
                  ),
                  side: BorderSide(
                    color: _tab == i
                        ? AppColors.primary.withValues(alpha: 0.5)
                        : theme.dividerColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _table() {
    final items = _filtered;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: items.isEmpty
          ? EmptyState(
              icon: Icons.notifications_off_outlined,
              message: 'No hay notificaciones en esta categoría.'.tr,
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _notificationCard(items[i]),
                      ],
                    ],
                  );
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      dataRowMinHeight: 68,
                      dataRowMaxHeight: 100,
                      columns: const [
                        DataColumn(label: Text('TIPO / MÓDULO')),
                        DataColumn(label: Text('DETALLES DEL SUCESO')),
                        DataColumn(label: Text('FECHA / HORA')),
                        DataColumn(label: Text('ACCIONES')),
                      ],
                      rows: [
                        for (final n in items)
                          DataRow(
                            color: WidgetStatePropertyAll(
                              n.leida
                                  ? Colors.transparent
                                  : AppColors.primary.withValues(alpha: 0.04),
                            ),
                            cells: [
                              DataCell(_tipoChip(n)),
                              DataCell(
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 420,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        n.titulo,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: n.leida
                                              ? FontWeight.w600
                                              : FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        n.detalle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  n.fecha,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: n.leida
                                          ? 'Marcar como no leída'.tr
                                          : 'Marcar como leída'.tr,
                                      onPressed: () =>
                                          _state.toggleNotificationRead(n.id),
                                      icon: Icon(
                                        n.leida
                                            ? Icons.mark_email_unread_outlined
                                            : Icons.mark_email_read_outlined,
                                        size: 18,
                                      ),
                                    ),
                                    if (n.route != null)
                                      IconButton(
                                        tooltip: 'Ir al módulo'.tr,
                                        onPressed: () => _openModule(n),
                                        icon: const Icon(
                                          Icons.open_in_new,
                                          size: 18,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    TextButton(
                                      onPressed: () => _ver(n),
                                      child: Text('Ver'.tr),
                                    ),
                                    IconButton(
                                      tooltip: 'Eliminar'.tr,
                                      onPressed: () => _delete(n),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                        color: AppColors.danger,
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
                );
              },
            ),
    );
  }

  Widget _notificationCard(AppNotification notification) {
    return Container(
      color: notification.leida
          ? Colors.transparent
          : AppColors.primary.withValues(alpha: 0.04),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  notification.titulo,
                  style: TextStyle(
                    fontWeight: notification.leida
                        ? FontWeight.w600
                        : FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: notification.leida
                    ? 'Marcar como no leída'.tr
                    : 'Marcar como leída'.tr,
                visualDensity: VisualDensity.compact,
                onPressed: () => _state.toggleNotificationRead(notification.id),
                icon: Icon(
                  notification.leida
                      ? Icons.mark_email_unread_outlined
                      : Icons.mark_email_read_outlined,
                  size: 18,
                ),
              ),
              IconButton(
                tooltip: 'Eliminar'.tr,
                visualDensity: VisualDensity.compact,
                onPressed: () => _delete(notification),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            notification.detalle,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _tipoChip(notification),
                  Text(
                    notification.fecha,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (notification.route != null)
                    TextButton(
                      onPressed: () => _openModule(notification),
                      child: Text('Ir al módulo'.tr),
                    ),
                  TextButton(
                    onPressed: () => _ver(notification),
                    child: Text('Ver'.tr),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tipoChip(AppNotification n) {
    final color = _colorFor(n);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!n.leida)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 8),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        StatusChip(label: n.effectiveModule, color: color),
      ],
    );
  }

  Color _colorFor(AppNotification n) {
    if (n.critica) return AppColors.danger;
    switch (n.tipo) {
      case 'Producción':
      case 'Lotes':
        return AppColors.success;
      case 'Tratamiento':
      case 'Morbilidad':
        return AppColors.warning;
      case 'Finanzas':
        return AppColors.emerald900;
      default:
        return AppColors.info;
    }
  }

  Widget _footerStatus() {
    final isConnected = _state.isRemoteConnected;
    final hasError = _state.lastSyncError != null;
    final statusIcon = hasError
        ? Icons.cloud_off_outlined
        : isConnected
        ? Icons.cloud_done_outlined
        : Icons.storage_outlined;
    final statusColor = hasError
        ? AppColors.danger
        : isConnected
        ? AppColors.success
        : AppColors.info;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Icon(statusIcon, size: 16, color: statusColor),
            Text(
              _state.serverStatusLabel,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (_state.isRemoteConfigured)
              TextButton.icon(
                onPressed: _state.isSyncing ? null : _state.syncFromRemote,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text('Sincronizar'.tr),
              ),
          ],
        ),
        const Text(
          'Granja Digital SENA • 2026',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }

  void _openModule(AppNotification n) {
    if (!n.leida) _state.markNotificationRead(n.id);
    final route = n.route;
    if (route != null && route.isNotEmpty) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  void _delete(AppNotification n) {
    _state.removeNotificacion(n.id);
    showAppToast(
      context,
      title: '¡Registro eliminado!',
      message: 'Notificación "${n.titulo}" eliminada.',
      isDelete: true,
    );
  }

  void _ver(AppNotification n) {
    if (!n.leida) _state.markNotificationRead(n.id);
    showDialog<void>(
      context: context,
      builder: (ctx) => _NotificationDetailDialog(
        notification: n,
        onToggleRead: () {
          _state.toggleNotificationRead(n.id);
          Navigator.pop(ctx);
        },
        onOpenModule: n.route == null
            ? null
            : () {
                Navigator.pop(ctx);
                Navigator.pushReplacementNamed(context, n.route!);
              },
        onDelete: () {
          _state.removeNotificacion(n.id);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

/// Responsive notification details dialog matching the lote details widget layout.
class _NotificationDetailDialog extends StatelessWidget {
  const _NotificationDetailDialog({
    required this.notification,
    required this.onToggleRead,
    required this.onDelete,
    this.onOpenModule,
  });

  final AppNotification notification;
  final VoidCallback onToggleRead;
  final VoidCallback onDelete;
  final VoidCallback? onOpenModule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 600;
    final accentColor = notification.critica ? AppColors.danger : AppColors.info;
    final headerIcon = notification.critica
        ? Icons.warning_amber_rounded
        : Icons.notifications_active_outlined;

    return Dialog(
      insetPadding: EdgeInsets.all(isCompact ? 12 : 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: size.height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 16 : 24,
                isCompact ? 14 : 20,
                isCompact ? 10 : 16,
                12,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(headerIcon, color: accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification.titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${notification.effectiveModule} · ${notification.fecha}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar'.tr,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.dividerColor),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isCompact ? 14 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const gap = 10.0;
                        final width = constraints.maxWidth;
                        final tiles = [
                          _NotifMetricTile(
                            icon: Icons.label_outline,
                            label: 'Módulo / Categoría',
                            value: notification.effectiveModule,
                            color: accentColor,
                          ),
                          _NotifMetricTile(
                            icon: notification.critica
                                ? Icons.priority_high_rounded
                                : Icons.info_outline,
                            label: 'Prioridad',
                            value: notification.critica
                                ? 'Crítica'
                                : 'Informativa',
                            color: notification.critica
                                ? AppColors.danger
                                : AppColors.primary,
                          ),
                        ];

                        if (width >= 240) {
                          final halfWidth = (width - gap) / 2;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final tile in tiles)
                                SizedBox(width: halfWidth, child: tile),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            tiles[0],
                            const SizedBox(height: gap),
                            tiles[1],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    _NotifSectionCard(
                      title: 'Detalle del suceso',
                      children: [
                        Text(
                          notification.detalle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _NotifSectionCard(
                      title: 'Información del registro',
                      children: [
                        _NotifInfoTile(
                          icon: Icons.schedule_outlined,
                          label: 'Fecha y hora',
                          value: notification.fecha,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.mark_email_read_outlined,
                              size: 17,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Estado',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            StatusChip(
                              label: notification.leida
                                  ? 'Leída'.tr
                                  : 'No leída'.tr,
                              color: notification.leida
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: theme.dividerColor),
            Padding(
              padding: EdgeInsets.all(isCompact ? 12 : 16),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: AppColors.danger,
                    ),
                    label: Text('Eliminar'.tr),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: BorderSide(
                        color: AppColors.danger.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onToggleRead,
                    icon: Icon(
                      notification.leida
                          ? Icons.mark_email_unread_outlined
                          : Icons.mark_email_read_outlined,
                      size: 18,
                    ),
                    label: Text(
                      notification.leida
                          ? 'Marcar como no leída'.tr
                          : 'Marcar como leída'.tr,
                    ),
                  ),
                  if (onOpenModule != null)
                    OutlinedButton.icon(
                      onPressed: onOpenModule,
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: Text('Ir al módulo'.tr),
                    ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Entendido'.tr),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifMetricTile extends StatelessWidget {
  const _NotifMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _NotifSectionCard extends StatelessWidget {
  const _NotifSectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _NotifInfoTile extends StatelessWidget {
  const _NotifInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 2,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
