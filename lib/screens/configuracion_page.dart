import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/i18n.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

class ConfiguracionPage extends StatelessWidget {
  const ConfiguracionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.configuracion,
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configuración del Sistema'.tr,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ajusta el tema, el idioma y tus preferencias.'.tr,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      state.resetSettings();
                      await _saveSettings(
                        context,
                        state,
                        successMessage:
                            'Valores restablecidos a los predeterminados',
                      );
                    },
                    icon: const Icon(Icons.restart_alt, size: 16),
                    label: Text('Restablecer Valores'.tr),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark
                          ? const Color(0xFFE2E8F0)
                          : const Color(0xFF475569),
                      side: BorderSide(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFCBD5E1),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await _saveSettings(
                        context,
                        state,
                        successMessage: 'Configuración guardada correctamente',
                      );
                    },
                    icon: const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: Text('Guardar Cambios'.tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildAppearanceSection(context, state, isDark),
              const SizedBox(height: 16),
              _buildEntryTimeSection(context, state, isDark),
              const SizedBox(height: 16),
              _buildLanguageSection(context, state, isDark),
              const SizedBox(height: 16),
              _buildPreferencesSection(context, state, isDark),
              const SizedBox(height: 16),
              _RenderServerSection(state: state, isDark: isDark),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Versión 2.4.0 (Build 2026.2) — Todos los Derechos Reservados',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark
                        ? const Color(0xFF64748B)
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppearanceSection(
    BuildContext context,
    AppState state,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final heading = Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.desktop_windows_outlined,
                      size: 20,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Apariencia'.tr,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Elige el aspecto de la aplicación.'.tr,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
              final preference = Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Preferencia Local'.tr,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF64748B),
                  ),
                ),
              );
              if (constraints.maxWidth < 480) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: 10),
                    Align(alignment: Alignment.centerRight, child: preference),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: 12),
                  preference,
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          _buildThemeCard(
            title: 'Modo Claro'.tr,
            mode: ThemeMode.light,
            isSelected: state.themeMode == ThemeMode.light,
            onTap: () async {
              state.setThemeMode(ThemeMode.light);
              await _saveSettings(context, state);
            },
            preview: _buildLightPreview(),
            isDark: isDark,
          ),
          const SizedBox(height: 14),
          _buildThemeCard(
            title: 'Modo Oscuro'.tr,
            mode: ThemeMode.dark,
            isSelected: state.themeMode == ThemeMode.dark,
            onTap: () async {
              state.setThemeMode(ThemeMode.dark);
              await _saveSettings(context, state);
            },
            preview: _buildDarkPreview(),
            isDark: isDark,
          ),
          const SizedBox(height: 14),
          _buildThemeCard(
            title: 'Automático'.tr,
            mode: ThemeMode.system,
            isSelected: state.themeMode == ThemeMode.system,
            onTap: () async {
              state.setThemeMode(ThemeMode.system);
              await _saveSettings(context, state);
            },
            preview: _buildAutoPreview(),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeCard({
    required String title,
    required ThemeMode mode,
    required bool isSelected,
    required VoidCallback onTap,
    required Widget preview,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF16A34A)
                    : (isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0)),
                width: isSelected ? 2.5 : 1,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(isSelected ? 9.5 : 11),
                    child: preview,
                  ),
                ),
                if (isSelected)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Color(0xFF16A34A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected
                  ? const Color(0xFF16A34A)
                  : (isDark
                        ? const Color(0xFFE2E8F0)
                        : const Color(0xFF1E293B)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightPreview() {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 7,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Spacer(),
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF93C5FD),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 5,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 5,
            width: 140,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDarkPreview() {
    return Container(
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 7,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Spacer(),
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF475569),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 5,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 5,
            width: 140,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAutoPreview() {
    return Row(
      children: [
        Expanded(child: _buildLightPreview()),
        Container(width: 1, color: const Color(0xFF64748B)),
        Expanded(child: _buildDarkPreview()),
      ],
    );
  }

  Widget _buildEntryTimeSection(
    BuildContext context,
    AppState state,
    bool isDark,
  ) {
    final parts = state.defaultEntryTime.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 8 : 8;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final initialTime = TimeOfDay(
      hour: hour.clamp(0, 23).toInt(),
      minute: minute.clamp(0, 59).toInt(),
    );

    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hora predeterminada de ingreso',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Se usará al crear nuevos registros de ingreso.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final selected = await showTimePicker(
                context: context,
                initialTime: initialTime,
              );
              if (selected == null || !context.mounted) return;

              state.setDefaultEntryTime(
                '${selected.hour.toString().padLeft(2, '0')}:'
                '${selected.minute.toString().padLeft(2, '0')}',
              );
              await _saveSettings(context, state);
            },
            icon: const Icon(Icons.access_time, size: 16),
            label: Text(initialTime.format(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSection(
    BuildContext context,
    AppState state,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    const languages = ['Español ', 'English ', 'Português '];

    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.language,
                  size: 20,
                  color: Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Idioma'.tr,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Idioma'.tr,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFCBD5E1),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: languages.contains(state.language)
                    ? state.language
                    : languages.first,
                isExpanded: true,
                dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF64748B),
                ),
                items: languages.map((lang) {
                  return DropdownMenuItem<String>(
                    value: lang,
                    child: Text(
                      lang,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (newLang) async {
                  if (newLang != null) {
                    state.setLanguage(newLang);
                    await _saveSettings(context, state);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection(
    BuildContext context,
    AppState state,
    bool isDark,
  ) {
    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recordar sesión activa en este dispositivo'.tr,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
              Switch.adaptive(
                value: state.rememberSession,
                activeTrackColor: const Color(0xFF16A34A),
                onChanged: (val) async {
                  state.setRememberSession(val);
                  await _saveSettings(context, state);
                },
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFF1F5F9)),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Notificaciones de escritorio'.tr,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
              Switch.adaptive(
                value: state.desktopNotifications,
                activeTrackColor: const Color(0xFF16A34A),
                onChanged: (val) async {
                  state.setDesktopNotifications(val);
                  await _saveSettings(context, state);
                },
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFF1F5F9)),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Auto-guardado'.tr,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Guarda borradores automáticamente cada 60 segundos.'.tr,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch.adaptive(
                value: state.autoSave,
                activeTrackColor: const Color(0xFF16A34A),
                onChanged: (val) async {
                  state.setAutoSave(val);
                  await _saveSettings(context, state);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _saveSettings(
    BuildContext context,
    AppState state, {
    String? successMessage,
  }) async {
    try {
      await state.saveSettings();
      if (successMessage != null && context.mounted) {
        showAppToast(
          context,
          title: '¡Configuración guardada!',
          message: successMessage,
        );
      }
    } on Exception catch (error) {
      if (context.mounted) {
        showAppToast(
          context,
          title: 'No se pudo guardar',
          message: error.toString(),
          type: AppToastType.error,
        );
      }
    }
  }
}

class _RenderServerSection extends StatefulWidget {
  const _RenderServerSection({required this.state, required this.isDark});

  final AppState state;
  final bool isDark;

  @override
  State<_RenderServerSection> createState() => _RenderServerSectionState();
}

class _RenderServerSectionState extends State<_RenderServerSection> {
  late final TextEditingController _urlController;
  late bool _useRemote;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.state.renderApiUrl);
    _useRemote = widget.state.useRemoteApi;
  }

  @override
  void didUpdateWidget(covariant _RenderServerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_urlController.text != widget.state.renderApiUrl &&
        widget.state.renderApiUrl.isNotEmpty) {
      _urlController.text = widget.state.renderApiUrl;
    }
    _useRemote = widget.state.useRemoteApi;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;

    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.cloud_sync_outlined,
                  size: 20,
                  color: Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Conexión al Servidor (Render)'.tr,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.serverStatusLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: widget.isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _useRemote,
                activeTrackColor: const Color(0xFF16A34A),
                onChanged: (val) async {
                  setState(() => _useRemote = val);
                  await state.configureRemoteApi(
                    baseUrl: _urlController.text.trim(),
                    enabled: val,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'URL base del backend en Render',
              hintText: 'https://tu-backend-avicola.onrender.com/api',
              prefixIcon: Icon(Icons.link_outlined, size: 18),
            ),
          ),
          if (state.lastSyncError != null) ...[
            const SizedBox(height: 10),
            Text(
              state.lastSyncError!,
              style: const TextStyle(color: AppColors.danger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: state.isSyncing
                    ? null
                    : () async {
                        await state.configureRemoteApi(
                          baseUrl: _urlController.text.trim(),
                          enabled: _useRemote,
                        );
                        final ok = await state.testRemoteConnection();
                        if (!context.mounted) return;
                        showAppToast(
                          context,
                          title: ok
                              ? 'Conexión exitosa'
                              : 'No se pudo conectar',
                          message: ok
                              ? 'El servidor en Render respondió correctamente.'
                              : (state.lastSyncError ??
                                    'Verifica la URL del backend.'),
                          isError: !ok,
                        );
                      },
                icon: const Icon(Icons.wifi_tethering, size: 16),
                label: Text('Probar conexión'.tr),
              ),
              ElevatedButton.icon(
                onPressed: (!state.isRemoteConfigured || state.isSyncing)
                    ? null
                    : () async {
                        final ok = await state.syncFromRemote();
                        if (!context.mounted) return;
                        showAppToast(
                          context,
                          title: ok
                              ? 'Datos sincronizados'
                              : 'Error de sincronización',
                          message: ok
                              ? 'Módulos actualizados desde Render.'
                              : (state.lastSyncError ??
                                    'No se pudieron descargar los datos.'),
                          isError: !ok,
                        );
                      },
                icon: const Icon(Icons.sync, size: 16),
                label: Text('Sincronizar'.tr),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
