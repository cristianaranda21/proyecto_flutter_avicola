import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

const List<String> _roles = [
  'Instructor lider',
  'Instructor investigador',
  'Aprendiz de contrato',
];

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  String _roleFilter = 'Todos';
  final _documentController = TextEditingController();

  AppState get _state => AppState.instance;

  @override
  void dispose() {
    _documentController.dispose();
    super.dispose();
  }

  /// Muestra un SnackBar personalizado similar a la imagen (tarjeta oscura con badge circular)
  void _showSuccessNotification(String message, {bool isDelete = false}) {
    final lower = message.toLowerCase();
    final isDel =
        isDelete || lower.contains('eliminad') || lower.contains('borrad');
    final isUpdate = lower.contains('actualizad');
    showAppToast(
      context,
      title: isDel
          ? '¡Registro eliminado!'
          : (isUpdate ? '¡Registro actualizado!' : '¡Registro guardado!'),
      message: message,
      isDelete: isDel,
    );
  }

  List<StaffUser> get _filtered {
    final query = _documentController.text.trim().toLowerCase();
    return _state.users.where((u) {
      final roleOk = _roleFilter == 'Todos' || u.role == _roleFilter;
      final searchOk =
          query.isEmpty ||
          u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.document.toLowerCase().contains(query);
      return roleOk && searchOk;
    }).toList();
  }

  void _applyFilter() => setState(() {});

  @override
  Widget build(BuildContext context) {
    _state.ensureSeeded();

    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final users = _filtered;
        return AppShell(
          currentRoute: AppRoutes.users,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Gestión de Usuarios'.tr,
                subtitle: 'Administra usuarios y sus accesos.'.tr,
                action: Wrap(
                  spacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _showRolesInfo,
                      icon: const Icon(Icons.security, size: 18),
                      label: Text('Roles'.tr),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showAddUserDialog,
                      icon: const Icon(Icons.person_add_alt, size: 18),
                      label: Text('Añadir Usuario'.tr),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _statsRow(),
              const SizedBox(height: 20),
              _filtersCard(),
              const SizedBox(height: 24),
              _usersTable(users),
            ],
          ),
        );
      },
    );
  }

  Widget _filtersCard() {
    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final rolField = DropdownButtonFormField<String>(
            initialValue: _roleFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Rol',
              prefixIcon: Icon(Icons.badge_outlined, size: 18),
            ),
            items: [
              const DropdownMenuItem(value: 'Todos', child: Text('Todos')),
              for (final r in _roles)
                DropdownMenuItem(value: r, child: Text(r)),
            ],
            onChanged: (v) => setState(() => _roleFilter = v ?? 'Todos'),
          );
          final searchField = TextFormField(
            controller: _documentController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Buscar por nombre, documento o correo...',
              prefixIcon: Icon(Icons.search, size: 18),
            ),
          );
          final filterBtn = ElevatedButton.icon(
            onPressed: _applyFilter,
            icon: const Icon(Icons.filter_list, size: 18),
            label: const Text('Filtrar'),
          );

          if (!wide) {
            return Column(
              children: [
                searchField,
                const SizedBox(height: 14),
                constraints.maxWidth < 430
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          rolField,
                          const SizedBox(height: 8),
                          filterBtn,
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: rolField),
                          const SizedBox(width: 8),
                          filterBtn,
                        ],
                      ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(flex: 2, child: rolField),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: searchField),
              const SizedBox(width: 16),
              filterBtn,
            ],
          );
        },
      ),
    );
  }

  Widget _usersTable(List<StaffUser> users) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                const Icon(Icons.circle, size: 8, color: AppColors.success),
                const Text(
                  'DIRECTORIO DE USUARIOS',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
                Text(
                  '${users.length} registros encontrados',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (users.isEmpty)
            EmptyState(
              icon: Icons.group_off_outlined,
              message: _state.users.isEmpty
                  ? 'No hay usuarios registrados aún'
                  : 'No hay usuarios que coincidan con la búsqueda.',
              hint: _state.users.isEmpty
                  ? 'Comienza agregando un instructor o aprendiz.'
                  : null,
            )
          else if (MediaQuery.sizeOf(context).width < 760)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final u in users)
                    Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            StatusChip(
                              label: u.role,
                              color: AppColors.emerald900,
                            ),
                            Text(
                              u.email,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Documento: ${u.document} · Teléfono: ${u.phone}',
                            ),
                            Text('Residencia: ${u.residence}'),
                            Text(
                              'Ingreso: ${u.joinDate}${u.joinTime.isEmpty ? '' : ' · ${u.joinTime}'} · ${u.active ? 'Activo' : 'Inhabilitado'}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            Wrap(
                              spacing: 4,
                              children: [
                                IconButton(
                                  tooltip: u.active
                                      ? 'Inhabilitar'.tr
                                      : 'Habilitar'.tr,
                                  icon: Icon(
                                    u.active
                                        ? Icons.block_outlined
                                        : Icons.check_circle_outline,
                                    color: u.active
                                        ? AppColors.warning
                                        : AppColors.success,
                                  ),
                                  onPressed: () => _toggleUserStatus(u),
                                ),
                                IconButton(
                                  tooltip: 'Editar'.tr,
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.success,
                                  ),
                                  onPressed: () => _showEditUserDialog(u),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar'.tr,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.danger,
                                  ),
                                  onPressed: () => _deleteUser(u),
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
                  DataColumn(label: Text('NOMBRE')),
                  DataColumn(label: Text('E-MAIL')),
                  DataColumn(label: Text('TELÉFONO')),
                  DataColumn(label: Text('Nº DOCUMENTO')),
                  DataColumn(label: Text('ROL')),
                  DataColumn(label: Text('RESIDENCIA')),
                  DataColumn(label: Text('INGRESO')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                rows: [
                  for (final u in users)
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            u.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        DataCell(Text(u.email)),
                        DataCell(Text(u.phone)),
                        DataCell(Text(u.document)),
                        DataCell(
                          StatusChip(
                            label: u.role,
                            color: AppColors.emerald900,
                          ),
                        ),
                        DataCell(Text(u.residence)),
                        DataCell(
                          Text(
                            u.joinTime.isEmpty
                                ? u.joinDate
                                : '${u.joinDate} · ${u.joinTime}',
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: u.active
                                    ? 'Inhabilitar'.tr
                                    : 'Habilitar'.tr,
                                icon: Icon(
                                  u.active
                                      ? Icons.block_outlined
                                      : Icons.check_circle_outline,
                                  color: u.active
                                      ? AppColors.warning
                                      : AppColors.success,
                                  size: 20,
                                ),
                                onPressed: () => _toggleUserStatus(u),
                              ),
                              IconButton(
                                tooltip: 'Editar'.tr,
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: AppColors.success,
                                  size: 20,
                                ),
                                onPressed: () => _showEditUserDialog(u),
                              ),
                              IconButton(
                                tooltip: 'Eliminar'.tr,
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.danger,
                                  size: 20,
                                ),
                                onPressed: () => _deleteUser(u),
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

  Widget _statsRow() {
    final total = _state.users.length;
    final activos = _state.usuariosActivos;
    final inactivos = _state.usuariosInhabilitados;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stats = [
          (
            label: 'Total Usuarios',
            value: '$total',
            icon: Icons.groups_outlined,
            color: AppColors.info,
          ),
          (
            label: 'Usuarios Activos',
            value: '$activos',
            icon: Icons.person_outline,
            color: AppColors.success,
          ),
          (
            label: 'Inhabilitados',
            value: '$inactivos',
            icon: Icons.person_off_outlined,
            color: AppColors.danger,
          ),
        ];
        final cards = [
          for (final stat in stats)
            _statBlock(stat.label, stat.value, stat.icon, stat.color),
        ];
        if (constraints.maxWidth < 420) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                cards[i],
                if (i < cards.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        }
        if (constraints.maxWidth < 720) {
          return Row(
            children: [
              for (var i = 0; i < stats.length; i++) ...[
                Expanded(
                  child: _statBlock(
                    stats[i].label,
                    stats[i].value,
                    stats[i].icon,
                    stats[i].color,
                    compact: true,
                  ),
                ),
                if (i < stats.length - 1) const SizedBox(width: 8),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i < cards.length - 1) const SizedBox(width: 16),
            ],
          ],
        );
      },
    );
  }

  Widget _statBlock(
    String label,
    String value,
    IconData icon,
    Color color, {
    bool compact = false,
  }) {
    if (compact) {
      return SectionCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(icon, color: color, size: 15),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      );
    }
    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textMuted)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRolesInfo() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Roles del sistema'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RoleRow(
              'Instructor lider',
              'Acceso total: usuarios, finanzas y reportes.',
            ),
            SizedBox(height: 12),
            _RoleRow('Instructor investigador', 'Registros, lotes y reportes.'),
            SizedBox(height: 12),
            _RoleRow('Aprendiz de contrato', 'Registro de datos operativos.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog() {
    final name = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    final document = TextEditingController();
    final residence = TextEditingController();
    final joinDate = TextEditingController(text: Formatters.today());
    final joinTime = TextEditingController(text: Formatters.nowTime());
    String role = _roles.first;

    showFormDialog(
      context,
      title: 'Añadir Usuario',
      child: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Nombre completo', required: true),
            TextField(controller: name),
            const SizedBox(height: 14),
            const FieldLabel('Correo electrónico', required: true),
            TextField(controller: email),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Teléfono'),
                  TextField(controller: phone),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Nº Documento'),
                  TextField(controller: document),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Rol', required: true),
            DropdownButtonFormField<String>(
              initialValue: role,
              items: [
                for (final r in _roles)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (v) => setDialogState(() => role = v ?? role),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Residencia'),
            TextField(controller: residence),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Fecha de ingreso'),
                  AppDateField(controller: joinDate),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Hora de ingreso'),
                  AppTimeField(controller: joinTime),
                ],
              ),
            ),
          ],
        ),
      ),
      onSave: () {
        if (name.text.trim().isEmpty) {
          showAppSnackBar(context, 'El nombre es obligatorio', error: true);
          return;
        }
        _state.addUser(
          StaffUser(
            id: _state.nextUserId(),
            name: name.text.trim(),
            email: email.text.trim(),
            phone: phone.text.trim(),
            document: document.text.trim(),
            role: role,
            residence: residence.text.trim(),
            joinDate: joinDate.text.trim(),
            joinTime: joinTime.text.trim(),
            active: true,
          ),
        );
        _showSuccessNotification('Usuario guardado correctamente');
      },
    );
  }

  Future<void> _toggleUserStatus(StaffUser user) async {
    final currentStatus = user.active;
    final newStatus = !currentStatus;
    final actionText = newStatus ? 'habilitar' : 'inhabilitar';

    final ok = await confirmDialog(
      context,
      title: '${newStatus ? 'Habilitar' : 'Inhabilitar'} usuario',
      message: '¿Deseas $actionText a ${user.name}?',
    );
    if (!mounted) return;
    if (ok) {
      _state.updateUser(
        StaffUser(
          id: user.id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          document: user.document,
          role: user.role,
          residence: user.residence,
          joinDate: user.joinDate,
          joinTime: user.joinTime,
          active: newStatus,
        ),
      );
      _showSuccessNotification(
        'Usuario ${newStatus ? 'habilitado' : 'inhabilitado'} correctamente',
      );
    }
  }

  Future<void> _deleteUser(StaffUser user) async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar usuario',
      message: '¿Deseas eliminar a ${user.name}?',
    );
    if (!mounted) return;
    if (ok) {
      _state.removeUser(user.id);
      _showSuccessNotification('Usuario eliminado correctamente');
    }
  }

  void _showEditUserDialog(StaffUser u) {
    final name = TextEditingController(text: u.name);
    final email = TextEditingController(text: u.email);
    final phone = TextEditingController(text: u.phone);
    final document = TextEditingController(text: u.document);
    final residence = TextEditingController(text: u.residence);
    final joinDate = TextEditingController(text: u.joinDate);
    final joinTime = TextEditingController(text: u.joinTime);
    String role = _roles.contains(u.role) ? u.role : _roles.first;

    showFormDialog(
      context,
      title: 'Editar Usuario',
      child: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Nombre completo', required: true),
            TextField(controller: name),
            const SizedBox(height: 14),
            const FieldLabel('Correo electrónico', required: true),
            TextField(controller: email),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Teléfono'),
                  TextField(controller: phone),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Nº Documento'),
                  TextField(controller: document),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Rol', required: true),
            DropdownButtonFormField<String>(
              initialValue: role,
              items: [
                for (final r in _roles)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (v) => setDialogState(() => role = v ?? role),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Residencia'),
            TextField(controller: residence),
            const SizedBox(height: 14),
            _responsivePair(
              ctx,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Fecha de ingreso'),
                  AppDateField(controller: joinDate),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Hora de ingreso'),
                  AppTimeField(controller: joinTime),
                ],
              ),
            ),
          ],
        ),
      ),
      onSave: () {
        if (name.text.trim().isEmpty) {
          showAppSnackBar(context, 'El nombre es obligatorio', error: true);
          return;
        }
        _state.updateUser(
          StaffUser(
            id: u.id,
            name: name.text.trim(),
            email: email.text.trim(),
            phone: phone.text.trim(),
            document: document.text.trim(),
            role: role,
            residence: residence.text.trim(),
            joinDate: joinDate.text.trim(),
            joinTime: joinTime.text.trim(),
            active: u.active,
          ),
        );
        _showSuccessNotification('Usuario actualizado correctamente');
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

class _RoleRow extends StatelessWidget {
  const _RoleRow(this.title, this.description);

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(
          description,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
