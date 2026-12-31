import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/player_data_manager.dart';
import '../../navigation/ui/app_navigation.dart';
import '../data/hunter_class_model.dart';
import '../logic/hunter_auth_service.dart';
import 'hunter_login_screen.dart';
import 'widgets/system_auth_shell.dart';

class HunterRegistrationScreen extends StatefulWidget {
  final HunterAuthService authService;

  const HunterRegistrationScreen({
    super.key,
    this.authService = const LocalHunterAuthService(),
  });

  @override
  State<HunterRegistrationScreen> createState() =>
      _HunterRegistrationScreenState();
}

class _HunterRegistrationScreenState extends State<HunterRegistrationScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  late final AnimationController _pulseController;

  bool _obscurePassword = true;
  bool _nameTouched = false;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  bool _isSubmitting = false;

  HunterClass? _selectedClass;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _nameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);

    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus && !_nameTouched) {
        setState(() => _nameTouched = true);
      } else {
        setState(() {});
      }
    });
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
      if (_nameFocus.hasFocus) _nameTouched = true;
      if (_emailFocus.hasFocus) _emailTouched = true;
      if (_passwordFocus.hasFocus) _passwordTouched = true;
      _submitError = null;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? get _nameError {
    final value = _nameController.text.trim();
    if (value.isEmpty) return '[ERROR: Hunter name is required]';
    if (value.length < 2) {
      return '[ERROR: Hunter name must be at least 2 characters]';
    }
    return null;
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
    final value = _passwordController.text;
    if (value.isEmpty) return '[ERROR: Password is required]';
    if (value.length < 6) {
      return '[ERROR: Password must be at least 6 characters]';
    }
    return null;
  }

  bool get _isFormValid =>
      _nameError == null &&
      _emailError == null &&
      _passwordError == null &&
      _selectedClass != null;

  Future<void> _handleAwaken() async {
    if (!_isFormValid || _isSubmitting) {
      setState(() {
        _nameTouched = true;
        _emailTouched = true;
        _passwordTouched = true;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    HapticFeedback.heavyImpact();

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final chosenClass = _selectedClass!;

    try {
      final authResult = await widget.authService.registerHunter(
        name: name,
        email: email,
        password: password,
      );

      if (!authResult.success) {
        if (!mounted) return;
        setState(() {
          _submitError =
              authResult.errorMessage ?? '[ERROR: Registration failed]';
          _isSubmitting = false;
        });
        return;
      }

      if (!mounted) return;
      final playerData = context.read<PlayerDataManager>();
      await playerData.registerHunter(
        name: name,
        email: email,
        hunterClass: chosenClass,
      );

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
        _submitError = '[ERROR: System initialization failed]';
        _isSubmitting = false;
      });
    }
  }

  void _onSignInTapped() {
    HapticFeedback.selectionClick();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) =>
            HunterLoginScreen(authService: widget.authService),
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
            badgeText: '[ SYSTEM ALERT ]',
            title: 'PLAYER REGISTRATION',
            subtitle:
                'Enter your credentials and select your starting class to awaken.',
          ),
          const SizedBox(height: 24),
          _buildCredentialsSection(),
          const SizedBox(height: 24),
          _buildClassSelectionSection(),
          if (_submitError != null) ...[
            const SizedBox(height: 14),
            SystemAuthErrorBanner(message: _submitError!),
          ],
          const SizedBox(height: 26),
          SystemAuthGradientButton(
            label: 'AWAKEN',
            enabled: _isFormValid,
            isLoading: _isSubmitting,
            onTap: _handleAwaken,
          ),
          const SizedBox(height: 14),
          _buildSignInLink(),
        ],
      ),
    );
  }

  Widget _buildCredentialsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SystemAuthSectionLabel(title: 'HUNTER CREDENTIALS'),
        const SizedBox(height: 12),
        SystemAuthInputField(
          label: 'HUNTER NAME',
          hint: 'e.g., Sung Jin-Woo',
          controller: _nameController,
          focusNode: _nameFocus,
          prefixIcon: Icons.person_outline,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _emailFocus.requestFocus(),
          errorText: _nameTouched ? _nameError : null,
        ),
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
          hint: 'Minimum 6 characters',
          controller: _passwordController,
          focusNode: _passwordFocus,
          prefixIcon: Icons.lock_outline,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => FocusScope.of(context).unfocus(),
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
      ],
    );
  }

  Widget _buildClassSelectionSection() {
    const classes = HunterClass.all;
    final rows = <Widget>[];
    for (int i = 0; i < classes.length; i += 2) {
      final first = classes[i];
      final second = i + 1 < classes.length ? classes[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildClassCard(first)),
              const SizedBox(width: 10),
              Expanded(
                child: second != null
                    ? _buildClassCard(second)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < classes.length) {
        rows.add(const SizedBox(height: 10));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SystemAuthSectionLabel(title: 'SELECT STARTING CLASS'),
            if (_selectedClass != null)
              Text(
                '[ ${_selectedClass!.id} ]',
                style: const TextStyle(
                  color: SystemAuthColors.neonCyan,
                  fontFamily: 'Courier',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...rows,
      ],
    );
  }

  Widget _buildClassCard(HunterClass hunterClass) {
    final bool isSelected = _selectedClass?.id == hunterClass.id;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedClass = hunterClass;
          _submitError = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: isSelected
              ? SystemAuthColors.neonCyan.withValues(alpha: 0.12)
              : const Color(0xFF0A101B).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? SystemAuthColors.neonCyan
                : Colors.white.withValues(alpha: 0.12),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: SystemAuthColors.neonCyan.withValues(alpha: 0.3),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? SystemAuthColors.neonCyan.withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? SystemAuthColors.neonCyan.withValues(alpha: 0.7)
                          : Colors.white12,
                    ),
                  ),
                  child: Icon(
                    hunterClass.icon,
                    size: 16,
                    color: isSelected
                        ? SystemAuthColors.neonCyan
                        : Colors.white70,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hunterClass.name.toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? SystemAuthColors.neonCyan
                          : Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    size: 14,
                    color: SystemAuthColors.neonCyan,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hunterClass.focus,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                _buildStatChip('STR', hunterClass.strBoost, isSelected),
                _buildStatChip('VIT', hunterClass.vitBoost, isSelected),
                _buildStatChip('AGI', hunterClass.agiBoost, isSelected),
                _buildStatChip('INT', hunterClass.intBoost, isSelected),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, int value, bool isSelected) {
    final bool isHighlight = value >= 10;
    final Color textColor = isSelected
        ? (isHighlight ? SystemAuthColors.neonCyan : Colors.white70)
        : (isHighlight ? Colors.white70 : Colors.white38);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? SystemAuthColors.neonCyan.withValues(
                alpha: isHighlight ? 0.14 : 0.06,
              )
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: isSelected && isHighlight
              ? SystemAuthColors.neonCyan.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.08),
          width: 0.8,
        ),
      ),
      child: Text(
        '$label +$value',
        style: TextStyle(
          color: textColor,
          fontFamily: 'Courier',
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildSignInLink() {
    return Center(
      child: TextButton(
        onPressed: _onSignInTapped,
        style: TextButton.styleFrom(
          foregroundColor: Colors.white54,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        child: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 12, color: Colors.white54),
            children: [
              TextSpan(text: 'Already Awakened? '),
              TextSpan(
                text: 'Sign In',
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
    );
  }
}
