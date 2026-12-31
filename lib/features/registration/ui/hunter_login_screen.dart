import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/player_data_manager.dart';
import '../../navigation/ui/app_navigation.dart';
import '../logic/hunter_auth_service.dart';
import 'hunter_registration_screen.dart';
import 'widgets/system_auth_shell.dart';

class HunterLoginScreen extends StatefulWidget {
  final HunterAuthService authService;

  const HunterLoginScreen({
    super.key,
    this.authService = const LocalHunterAuthService(),
  });

  @override
  State<HunterLoginScreen> createState() => _HunterLoginScreenState();
}

class _HunterLoginScreenState extends State<HunterLoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  late final AnimationController _pulseController;

  bool _obscurePassword = true;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  bool _isSubmitting = false;
  String? _authError;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _emailController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);

    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus && !_emailTouched) {
        setState(() => _emailTouched = true);
      } else {
        setState(() {});
      }
    });
    _passwordFocus.addListener(() {
      if (!_passwordFocus.hasFocus && !_passwordTouched) {
        setState(() => _passwordTouched = true);
      } else {
        setState(() {});
      }
    });
  }

  void _onFieldChanged() {
    if (!mounted) return;
    setState(() {
      if (_emailFocus.hasFocus) _emailTouched = true;
      if (_passwordFocus.hasFocus) _passwordTouched = true;
      _authError = null;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? get _emailError {
    final value = _emailController.text.trim();
    if (value.isEmpty) return '[ERROR: Email address is required]';
    if (!LocalHunterAuthService.isValidEmail(value)) {
      return '[ERROR: Invalid email format]';
    }
    return null;
  }

  String? get _passwordError {
    if (_passwordController.text.isEmpty) {
      return '[ERROR: Password is required]';
    }
    return null;
  }

  bool get _isFormValid => _emailError == null && _passwordError == null;

  /// Verifies entered credentials via the pluggable auth boundary so Firebase
  /// Auth or a custom backend can replace LocalHunterAuthService later.
  Future<bool> authenticateUser(String email, String password) {
    return widget.authService.authenticateUser(email, password);
  }

  Future<void> _handleLogin() async {
    if (!_isFormValid || _isSubmitting) {
      setState(() {
        _emailTouched = true;
        _passwordTouched = true;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    HapticFeedback.heavyImpact();

    setState(() {
      _isSubmitting = true;
      _authError = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      final isAuthenticated = await authenticateUser(email, password);
      if (!mounted) return;

      if (!isAuthenticated) {
        setState(() {
          _authError =
              '[ SYSTEM ERROR: Authentication failed. Check your credentials. ]';
          _isSubmitting = false;
        });
        return;
      }

      await context.read<PlayerDataManager>().completeLogin();
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (context, animation, secondaryAnimation) =>
              const AppNavigation(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _authError =
            '[ SYSTEM ERROR: Authentication failed. Check your credentials. ]';
        _isSubmitting = false;
      });
    }
  }

  void _onForgotPasswordTapped() {
    HapticFeedback.selectionClick();
    // TODO: Wire password recovery flow once backend authentication is added.
    showSystemAuthNoticeDialog(
      context: context,
      title: '[ SYSTEM RECOVERY ]',
      message:
          'Password recovery will activate once cloud authentication is deployed.',
    );
  }

  void _onRegisterTapped() {
    HapticFeedback.selectionClick();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) =>
            HunterRegistrationScreen(authService: widget.authService),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SystemAuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SystemAuthHeader(
            pulseAnimation: _pulseController,
            badgeText: '[ SYSTEM AUTHENTICATION ]',
            title: 'HUNTER LOGIN',
            subtitle: 'Enter your credentials to reconnect to the System.',
          ),
          const SizedBox(height: 24),
          const SystemAuthSectionLabel(title: 'ACCESS CREDENTIALS'),
          const SizedBox(height: 14),
          SystemAuthInputField(
            label: 'EMAIL ADDRESS',
            hint: 'hunter@shadowroutine.app',
            controller: _emailController,
            focusNode: _emailFocus,
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _passwordFocus.requestFocus(),
            errorText: _emailTouched ? _emailError : null,
          ),
          const SizedBox(height: 14),
          SystemAuthInputField(
            label: 'PASSWORD',
            hint: 'Enter your password',
            controller: _passwordController,
            focusNode: _passwordFocus,
            prefixIcon: Icons.lock_outline,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleLogin(),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _passwordFocus.hasFocus
                    ? SystemAuthColors.neonCyan
                    : Colors.white38,
                size: 20,
              ),
            ),
            errorText: _passwordTouched ? _passwordError : null,
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _onForgotPasswordTapped,
              style: TextButton.styleFrom(
                foregroundColor: SystemAuthColors.neonCyan,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: SystemAuthColors.neonCyan,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (_authError != null) ...[
            const SizedBox(height: 14),
            SystemAuthErrorBanner(message: _authError!),
          ],
          const SizedBox(height: 24),
          SystemAuthGradientButton(
            label: 'ACCESS SYSTEM',
            enabled: _isFormValid,
            isLoading: _isSubmitting,
            onTap: _handleLogin,
          ),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: _onRegisterTapped,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white54,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
              ),
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                  children: [
                    TextSpan(text: 'New Hunter? '),
                    TextSpan(
                      text: 'Register Here',
                      style: TextStyle(
                        color: SystemAuthColors.neonCyan,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        decorationColor: SystemAuthColors.neonCyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
