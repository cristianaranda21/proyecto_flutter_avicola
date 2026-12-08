import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../routes.dart';
import '../widgets/ui.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _recoveryEmailController = TextEditingController();
  final _recoveryCodeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = false;
  int _recoveryStep = 0;

  static const _brandGreen = Color(0xFF39A900);
  static const _demoRecoveryCode = '123456';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _recoveryEmailController.dispose();
    _recoveryCodeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startPasswordRecovery() {
    setState(() {
      _recoveryStep = 1;
      _recoveryEmailController.text = _emailController.text.trim();
    });
  }

  void _returnToLogin() {
    setState(() {
      _recoveryStep = 0;
      _recoveryCodeController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    });
  }

  void _goToPreviousRecoveryStep() {
    setState(() {
      if (_recoveryStep == 1 || _recoveryStep == 4) {
        _recoveryStep = 0;
        _recoveryCodeController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      } else {
        _recoveryStep--;
        if (_recoveryStep == 1) _recoveryCodeController.clear();
        if (_recoveryStep == 2) {
          _newPasswordController.clear();
          _confirmPasswordController.clear();
        }
      }
    });
  }

  void _sendRecoveryEmail() {
    final email = _recoveryEmailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showAppToast(
        context,
        title: 'Correo electrónico no válido',
        message: 'Ingresa un correo electrónico válido para continuar.',
        isError: true,
      );
      return;
    }

    setState(() {
      _recoveryStep = 2;
      _recoveryCodeController.clear();
    });
  }

  Future<void> _login() async {
    final username = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (AppState.instance.isRemoteConfigured) {
      final ok = await AppState.instance.loginWithRemote(username, password);
      if (!mounted) return;
      if (!ok) {
        showAppToast(
          context,
          title: '¡Acceso denegado!',
          message:
              AppState.instance.lastSyncError ??
              'No se pudo iniciar sesión en el servidor Render.',
          isError: true,
        );
        return;
      }
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      return;
    }

    final normalized = username.toLowerCase();
    final role = switch (normalized) {
      'admin' || 'admin.lider@granja.com' => AppRole.admin,
      'aprendiz' || 'aprendiz.sena@granja.com' => AppRole.aprendiz,
      'investigador' || 'investigador.sena@granja.com' => AppRole.investigador,
      _ => null,
    };

    if (role == null) {
      showAppToast(
        context,
        title: '¡Acceso denegado!',
        message: 'Usuario no reconocido. Usa admin, aprendiz o investigador.',
        isError: true,
      );
      return;
    }

    if (password != '12345') {
      showAppToast(
        context,
        title: '¡Acceso denegado!',
        message: 'La contraseña es incorrecta. Verifica e inténtalo de nuevo.',
        isError: true,
      );
      return;
    }

    AppState.instance.login(role);
    Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final theme = Theme.of(context);
    if (_recoveryStep > 0) {
      return _buildRecoveryScreen(context, compact);
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/images/logo-sena-verde-complementario-svg-2022.svg',
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'AVISENA COL',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(compact ? 16 : 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: EdgeInsets.all(compact ? 16 : 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Bienvenido',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.onSurface,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _LoginDescription(
                      descriptionColor:
                          theme.textTheme.bodyMedium?.color ??
                          theme.colorScheme.onSurface,
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Correo electrónico',
                        hintText: 'Ingrese su correo electrónico',
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onSurface,
                        ),
                        prefixIcon: null,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      onSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onSurface,
                        ),
                        hintText: 'Ingrese su contraseña',
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 64,
                      child: FilledButton(
                        onPressed: _login,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF39E600),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                        ),
                        child: const Text(
                          'INICIAR SESIÓN',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 24,
                              width: 24,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (value) => setState(
                                  () => _rememberMe = value ?? false,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Recordarme',
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: _startPasswordRecovery,
                          child: const Text('¿Olvidaste tu contraseña?'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecoveryScreen(BuildContext context, bool compact) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildRecoveryHeader(context, compact),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(compact ? 16 : 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: switch (_recoveryStep) {
                      1 => _buildRecoveryEmailCard(context),
                      2 => _buildCodeCard(context),
                      3 => _buildNewPasswordCard(context),
                      _ => _buildRecoveryCompleteCard(context),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecoveryHeader(BuildContext context, bool compact) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 32,
        vertical: 12,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/images/logo-sena-verde-complementario-svg-2022.svg',
                width: 30,
                height: 30,
              ),
              const SizedBox(width: 8),
              Text(
                'AVISENA COL',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  'Sistema de Gestión Avícola',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecoveryEmailCard(BuildContext context) {
    return _recoveryCard(
      children: [
        _recoveryIcon(Icons.mail_outline),
        const SizedBox(height: 14),
        Text(
          'Recuperar Contraseña',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ingresa el correo electrónico registrado en AVISENA COL para recibir tu código de seguridad.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        _recoveryFieldLabel('CORREO ELECTRÓNICO', context),
        TextField(
          controller: _recoveryEmailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _sendRecoveryEmail(),
          decoration: _recoveryInputDecoration(
            hint: 'ejemplo@avisena.edu.co',
            icon: Icons.mail_outline,
          ),
        ),
        const SizedBox(height: 14),
        _recoverySubmitButton(
          label: 'ENVIAR CÓDIGO',
          onPressed: _sendRecoveryEmail,
        ),
        const SizedBox(height: 8),
        _recoveryBackButton(
          label: 'Volver al inicio de sesión',
          onPressed: _returnToLogin,
        ),
      ],
    );
  }

  Widget _buildCodeCard(BuildContext context) {
    final theme = Theme.of(context);
    return _recoveryCard(
      children: [
        _recoveryIcon(Icons.mark_email_read_outlined),
        const SizedBox(height: 14),
        Text(
          'Verificar código',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ingresa el código de 6 dígitos para ${_recoveryEmailController.text.trim()}.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 17,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Modo demostración: no se envía correo. Usa el código $_demoRecoveryCode.',
                  style: TextStyle(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _recoveryFieldLabel('CÓDIGO DE SEGURIDAD', context),
        TextField(
          controller: _recoveryCodeController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 8,
          ),
          onSubmitted: (_) => _verifyRecoveryCode(),
          decoration: _recoveryInputDecoration(
            hint: '000000',
          ).copyWith(counterText: '', prefixIcon: null),
        ),
        const SizedBox(height: 14),
        _recoverySubmitButton(
          label: 'VERIFICAR CÓDIGO',
          onPressed: _verifyRecoveryCode,
        ),
        const SizedBox(height: 8),
        _recoveryBackButton(
          label: 'Cambiar correo electrónico',
          onPressed: _goToPreviousRecoveryStep,
        ),
      ],
    );
  }

  Widget _buildNewPasswordCard(BuildContext context) {
    final theme = Theme.of(context);
    return _recoveryCard(
      children: [
        _recoveryIcon(Icons.lock_reset_outlined),
        const SizedBox(height: 14),
        Text(
          'Crear nueva contraseña',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Elige una contraseña segura para tu cuenta.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        _recoveryFieldLabel('NUEVA CONTRASEÑA', context),
        TextField(
          controller: _newPasswordController,
          obscureText: _obscureNewPassword,
          autofillHints: const [AutofillHints.newPassword],
          decoration:
              _recoveryInputDecoration(
                hint: 'Mínimo 8 caracteres',
                icon: Icons.lock_outline,
              ).copyWith(
                suffixIcon: IconButton(
                  tooltip: _obscureNewPassword
                      ? 'Mostrar contraseña'
                      : 'Ocultar contraseña',
                  onPressed: () => setState(
                    () => _obscureNewPassword = !_obscureNewPassword,
                  ),
                  icon: Icon(
                    _obscureNewPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
        ),
        const SizedBox(height: 14),
        _recoveryFieldLabel('CONFIRMAR CONTRASEÑA', context),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _completePasswordRecovery(),
          decoration:
              _recoveryInputDecoration(
                hint: 'Repite la contraseña',
                icon: Icons.lock_outline,
              ).copyWith(
                suffixIcon: IconButton(
                  tooltip: _obscureConfirmPassword
                      ? 'Mostrar contraseña'
                      : 'Ocultar contraseña',
                  onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
        ),
        const SizedBox(height: 14),
        _recoverySubmitButton(
          label: 'CAMBIAR CONTRASEÑA',
          onPressed: _completePasswordRecovery,
        ),
        const SizedBox(height: 8),
        _recoveryBackButton(
          label: 'Volver al código',
          onPressed: _goToPreviousRecoveryStep,
        ),
      ],
    );
  }

  Widget _buildRecoveryCompleteCard(BuildContext context) {
    final theme = Theme.of(context);
    return _recoveryCard(
      children: [
        _recoveryIcon(Icons.check_circle_outline),
        const SizedBox(height: 14),
        Text(
          'Prueba de recuperación finalizada',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'La contraseña no se modificó. Para activar el restablecimiento real, conecta un servicio de autenticación y correo.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 13,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        _recoverySubmitButton(
          label: 'VOLVER AL INICIO DE SESIÓN',
          onPressed: _returnToLogin,
        ),
      ],
    );
  }

  void _verifyRecoveryCode() {
    if (_recoveryCodeController.text.length != 6) {
      showAppToast(
        context,
        title: 'Código incompleto',
        message: 'Ingresa los 6 dígitos para continuar.',
        isError: true,
      );
      return;
    }

    if (_recoveryCodeController.text != _demoRecoveryCode) {
      showAppToast(
        context,
        title: 'Código incorrecto',
        message: 'Verifica el código de demostración e inténtalo de nuevo.',
        isError: true,
      );
      return;
    }

    setState(() {
      _recoveryStep = 3;
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    });
  }

  void _completePasswordRecovery() {
    if (_newPasswordController.text.length < 8) {
      showAppToast(
        context,
        title: 'Contraseña muy corta',
        message: 'La contraseña debe tener al menos 8 caracteres.',
        isError: true,
      );
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      showAppToast(
        context,
        title: 'Las contraseñas no coinciden',
        message: 'Confirma que ambas contraseñas sean iguales.',
        isError: true,
      );
      return;
    }

    setState(() => _recoveryStep = 4);
  }

  Widget _recoveryIcon(IconData icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: _brandGreen.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: _brandGreen, size: 23),
    );
  }

  Widget _recoveryFieldLabel(String label, BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.35,
          ),
        ),
      ),
    );
  }

  Widget _recoveryBackButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_back, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _recoveryCard({required List<Widget> children}) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.65)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRecoveryProgress(context),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRecoveryProgress(BuildContext context) {
    final theme = Theme.of(context);
    final activeStep = _recoveryStep > 3 ? 3 : _recoveryStep;
    final stepName = switch (_recoveryStep) {
      1 => 'CORREO',
      2 => 'CÓDIGO',
      3 => 'CONTRASEÑA',
      _ => 'COMPLETADO',
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var step = 1; step <= 3; step++) ...[
              if (step > 1)
                Container(
                  width: 18,
                  height: 2,
                  color: step <= activeStep ? _brandGreen : theme.dividerColor,
                ),
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: step <= activeStep
                      ? _brandGreen
                      : theme.colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: step < activeStep || _recoveryStep == 4
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : Text(
                        '$step',
                        style: TextStyle(
                          color: step <= activeStep
                              ? Colors.white
                              : theme.colorScheme.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ],
          ],
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            _recoveryStep == 4 ? 'COMPLETADO' : 'PASO $activeStep: $stepName',
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.35,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _recoveryInputDecoration({
    required String hint,
    IconData? icon,
  }) {
    final theme = Theme.of(context);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
      filled: true,
      fillColor: theme.inputDecorationTheme.fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.dividerColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _brandGreen, width: 1.5),
      ),
    );
  }

  Widget _recoverySubmitButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: _brandGreen,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}

class _LoginDescription extends StatelessWidget {
  const _LoginDescription({required this.descriptionColor});

  final Color descriptionColor;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(color: descriptionColor, fontSize: 17, height: 1.55),
        children: const [
          TextSpan(text: 'Gestiona las actividades de tu unidad avícola en '),
          TextSpan(
            text: 'AVISENA COL.',
            style: TextStyle(
              color: Color(0xFF39E600),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
