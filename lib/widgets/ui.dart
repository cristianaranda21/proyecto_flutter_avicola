import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../theme/app_theme.dart';

/// A rounded white/dark card container used across every screen.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardPadding =
        padding ??
        EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 16 : 24);
    return Container(
      width: double.infinity,
      padding: cardPadding,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: theme.dividerColor),
      ),
      child: child,
    );
  }
}

/// Title + subtitle header with an optional trailing action widget.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: isCompact ? 12 : 16,
      runSpacing: isCompact ? 10 : 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style:
                  (isCompact
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.headlineSmall)
                      ?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
            ],
          ],
        ),
        ?action,
      ],
    );
  }
}

/// KPI card matching the dashboard stat tiles.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.positive = true,
    this.icon,
  });

  final String label;
  final String value;
  final String? change;
  final bool positive;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chipBg = positive
        ? AppColors.success.withValues(alpha: 0.12)
        : AppColors.danger.withValues(alpha: 0.12);
    final chipFg = positive ? AppColors.success : AppColors.danger;

    return SectionCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (change != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    change!,
                    style: TextStyle(
                      color: chipFg,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else if (icon != null)
                Icon(icon, color: AppColors.primary, size: 22),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small colored pill used for statuses / labels.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.filled = false,
  });

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: filled ? Colors.white : color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

/// Empty-state block with icon + message.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.hint,
  });

  final IconData icon;
  final String message;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Icon(icon, size: 56, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Label above a form field, matching the reference.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(
        spacing: 1,
        children: [
          Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (required)
            const Text(' *', style: TextStyle(color: AppColors.danger)),
        ],
      ),
    );
  }
}

class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.controller,
    this.hintText = 'dd/mm/aaaa',
    this.firstDate,
    this.lastDate,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime>? onChanged;

  Future<void> _selectDate(BuildContext context) async {
    final lowerBound = firstDate ?? DateTime(1900);
    final upperBound = lastDate ?? DateTime(2100);
    final parts = controller.text.split('/');
    final parsedDate = parts.length == 3
        ? DateTime.tryParse(
            '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}',
          )
        : null;
    var initialDate = parsedDate ?? DateTime.now();
    if (initialDate.isBefore(lowerBound)) initialDate = lowerBound;
    if (initialDate.isAfter(upperBound)) initialDate = upperBound;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: lowerBound,
      lastDate: upperBound,
      locale: const Locale('es'),
    );
    if (picked != null) {
      controller.text =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      onChanged?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: () => _selectDate(context),
      decoration: InputDecoration(
        hintText: hintText,
        suffixIcon: IconButton(
          tooltip: 'Seleccionar fecha',
          onPressed: () => _selectDate(context),
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
      ),
    );
  }
}

class AppTimeField extends StatelessWidget {
  const AppTimeField({
    super.key,
    required this.controller,
    this.hintText = '--:--',
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<TimeOfDay>? onChanged;

  Future<void> _selectTime(BuildContext context) async {
    final timeText = controller.text.trim().toLowerCase();
    final parts = timeText.split(':');
    var parsedHour = parts.isNotEmpty ? int.tryParse(parts.first) : null;
    final parsedMinute = parts.length > 1
        ? int.tryParse(parts[1].split(' ').first)
        : null;
    final isPm =
        timeText.contains('pm') ||
        (timeText.contains('p') && timeText.contains('m'));
    final isAm =
        timeText.contains('am') ||
        (timeText.contains('a') && timeText.contains('m'));
    if (parsedHour != null && parsedHour >= 1 && parsedHour <= 12) {
      if (isPm && parsedHour < 12) parsedHour += 12;
      if (isAm && parsedHour == 12) parsedHour = 0;
    }
    final initialTime =
        parsedHour != null &&
            parsedMinute != null &&
            parsedHour >= 0 &&
            parsedHour < 24 &&
            parsedMinute >= 0 &&
            parsedMinute < 60
        ? TimeOfDay(hour: parsedHour, minute: parsedMinute)
        : TimeOfDay.now();
    final selectedTime = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (popupContext) {
        var selectedDateTime = DateTime(
          2000,
          1,
          1,
          initialTime.hour,
          initialTime.minute,
        );
        return SafeArea(
          top: false,
          child: Container(
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      onPressed: () => Navigator.pop(popupContext),
                      child: const Text('Cancelar'),
                    ),
                    CupertinoButton(
                      onPressed: () =>
                          Navigator.pop(popupContext, selectedDateTime),
                      child: const Text('Aceptar'),
                    ),
                  ],
                ),
                SizedBox(
                  height: 216,
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    initialDateTime: selectedDateTime,
                    use24hFormat: false,
                    minuteInterval: 1,
                    onDateTimeChanged: (value) => selectedDateTime = value,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selectedTime != null) {
      controller.text =
          '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
      onChanged?.call(
        TimeOfDay(hour: selectedTime.hour, minute: selectedTime.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: () => _selectTime(context),
      decoration: InputDecoration(
        hintText: hintText,
        suffixIcon: IconButton(
          tooltip: 'Seleccionar hora',
          onPressed: () => _selectTime(context),
          icon: const Icon(Icons.access_time, size: 18),
        ),
      ),
    );
  }
}

/// Tipos de notificación toast
enum AppToastType { success, delete, error, info }

/// Muestra un toast flotante estilizado idéntico al diseño de la aplicación:
/// fondo oscuro (#0F172A), badge circular verde/rojo con checkmark, título en negrita
/// y descripción secundaria.
void showAppToast(
  BuildContext context, {
  required String title,
  required String message,
  AppToastType type = AppToastType.success,
  bool isDelete = false,
  bool isError = false,
  Duration duration = const Duration(seconds: 4),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();

  final isDel = isDelete || type == AppToastType.delete;
  final isErr = isError || type == AppToastType.error;

  final Color badgeBg = (isDel || isErr)
      ? const Color(0xFFEF4444)
      : const Color(0xFF00D287);

  final IconData badgeIcon = isDel
      ? Icons.check
      : isErr
      ? Icons.close
      : Icons.check;

  final Color iconColor = (isDel || isErr)
      ? Colors.white
      : const Color(0xFF0D1520);

  messenger.showSnackBar(
    SnackBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      duration: duration,
      content: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(badgeIcon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      message,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        decoration: TextDecoration.none,
                      ),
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
}

/// Simple feedback helper actualizado para coincidir con el diseño toast.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  final lower = message.toLowerCase();
  final isDel = lower.contains('eliminad') || lower.contains('borrad');
  if (error) {
    showAppToast(context, title: '¡Atención!', message: message, isError: true);
  } else if (isDel) {
    showAppToast(
      context,
      title: '¡Registro eliminado!',
      message: message,
      isDelete: true,
    );
  } else {
    showAppToast(context, title: '¡Registro guardado!', message: message);
  }
}

/// Confirmation dialog returning true when accepted.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Eliminar'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Modal wrapper used by every "add new" form.
Future<void> showFormDialog(
  BuildContext context, {
  required String title,
  required Widget child,
  required VoidCallback onSave,
  double maxWidth = 640,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final isCompact = MediaQuery.sizeOf(ctx).width < 600;
      return Dialog(
        insetPadding: EdgeInsets.all(isCompact ? 8 : 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: isCompact ? MediaQuery.sizeOf(ctx).height * 0.9 : 640,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isCompact ? 16 : 24,
                  isCompact ? 16 : 24,
                  isCompact ? 16 : 24,
                  8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: Theme.of(ctx).dividerColor),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isCompact ? 16 : 24),
                  child: child,
                ),
              ),
              Divider(height: 1, color: Theme.of(ctx).dividerColor),
              Padding(
                padding: EdgeInsets.all(isCompact ? 12 : 16),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: () {
                        onSave();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Guardar'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
