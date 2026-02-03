import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_controller.dart';
import 'package:sales_bets/features/auth/presentation/widgets/auth_form_field.dart';

/// Registration screen for new user sign-up.
///
/// Collects display name, email, password, and confirm password.
/// Includes inline validation and password-strength hints.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── Validation ──────────────────────────────────────────────────────────

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your display name.';
    }
    if (value.trim().length < AppConstants.minDisplayNameLength) {
      return 'Name must be at least ${AppConstants.minDisplayNameLength} characters.';
    }
    if (value.trim().length > AppConstants.maxDisplayNameLength) {
      return 'Name must be at most ${AppConstants.maxDisplayNameLength} characters.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address.';
    }
    final emailRegex = RegExp(r'^[\w\-.+]+@([\w-]+\.)+[\w-]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password.';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters.';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match.';
    }
    return null;
  }

  // ── Password strength ──────────────────────────────────────────────────

  _PasswordStrength _evaluateStrength(String password) {
    if (password.isEmpty) return _PasswordStrength.none;
    if (password.length < AppConstants.minPasswordLength) {
      return _PasswordStrength.weak;
    }

    int score = 0;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password)) score++;

    if (score <= 1) return _PasswordStrength.fair;
    if (score <= 2) return _PasswordStrength.good;
    return _PasswordStrength.strong;
  }

  // ── Actions ─────────────────────────────────────────────────────────────

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authControllerProvider.notifier).signUp(
          _emailController.text.trim(),
          _passwordController.text,
          _nameController.text.trim(),
        );

    if (!mounted) return;

    final error = ref.read(authControllerProvider).errorMessage;
    if (error != null) {
      _showError(error);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          duration: AppConstants.snackBarDuration,
        ),
      );
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.horizontalPadding * 1.5,
              vertical: AppConstants.verticalPadding,
            ),
            child: Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Logo & Branding ──────────────────────────────────
                    const SizedBox(height: 16),
                    Icon(
                      Icons.emoji_events_rounded,
                      size: 56,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Create Account',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Join ${AppConstants.appName} and start winning',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // ── Display Name ─────────────────────────────────────
                    AuthFormField(
                      controller: _nameController,
                      label: 'Display Name',
                      hint: 'How should we call you?',
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(Icons.person_outline),
                      validator: _validateName,
                      autofillHints: const [AutofillHints.name],
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 16),

                    // ── Email ────────────────────────────────────────────
                    AuthFormField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'you@example.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: _validateEmail,
                      autofillHints: const [AutofillHints.email],
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 16),

                    // ── Password ─────────────────────────────────────────
                    AuthFormField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'At least ${AppConstants.minPasswordLength} characters',
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(
                              () => _obscurePassword = !_obscurePassword);
                        },
                      ),
                      validator: _validatePassword,
                      autofillHints: const [AutofillHints.newPassword],
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 8),

                    // ── Password strength indicator ──────────────────────
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _passwordController,
                      builder: (context, value, _) {
                        final strength = _evaluateStrength(value.text);
                        if (strength == _PasswordStrength.none) {
                          return const SizedBox.shrink();
                        }
                        return _PasswordStrengthIndicator(strength: strength);
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Confirm Password ─────────────────────────────────
                    AuthFormField(
                      controller: _confirmPasswordController,
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() => _obscureConfirmPassword =
                              !_obscureConfirmPassword);
                        },
                      ),
                      validator: _validateConfirmPassword,
                      autofillHints: const [AutofillHints.newPassword],
                      onFieldSubmitted: (_) => _signUp(),
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 28),

                    // ── Create Account Button ────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: isLoading ? null : _signUp,
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.buttonBorderRadius,
                            ),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Create Account',
                                style:
                                    theme.textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Sign In Link ─────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color:
                                colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        GestureDetector(
                          onTap: isLoading
                              ? null
                              : () => context.goNamed(RouteNames.login),
                          child: Text(
                            'Sign In',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Password strength helpers ───────────────────────────────────────────────

enum _PasswordStrength {
  none,
  weak,
  fair,
  good,
  strong,
}

class _PasswordStrengthIndicator extends StatelessWidget {
  const _PasswordStrengthIndicator({required this.strength});

  final _PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    final (label, color, fraction) = switch (strength) {
      _PasswordStrength.none => ('', Colors.transparent, 0.0),
      _PasswordStrength.weak => ('Weak', Colors.red, 0.25),
      _PasswordStrength.fair => ('Fair', Colors.orange, 0.5),
      _PasswordStrength.good => ('Good', Colors.lightGreen, 0.75),
      _PasswordStrength.strong => ('Strong', Colors.green, 1.0),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: Colors.grey.shade800,
                color: color,
                minHeight: 4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
