import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/gradient_mesh.dart';
import '../../providers/auth_provider.dart';

/// Email + password sign-in / sign-up screen.
///
/// Editorial composition: brand mesh + oversized thin display heading floating
/// on canvas. On success, the router's redirect guard routes to `/onboarding`
/// or `/home`.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  /// Set when sign-up succeeds but the account still needs email verification
  /// (email confirmation is enabled in Supabase). Holds the address we sent to.
  String? _verificationEmail;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final repo = ref.read(authRepositoryProvider);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      if (_isSignUp) {
        final hasSession = await repo.signUp(email: email, password: password);
        // No session => email confirmation is on. Show a verify panel instead
        // of failing silently. With a session, the router redirect takes over.
        if (!hasSession && mounted) {
          setState(() => _verificationEmail = email);
        }
      } else {
        await repo.signInWithEmail(email: email, password: password);
      }
      // No manual navigation — the router redirect reacts to auth state.
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage = 'Something went wrong. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          const Positioned.fill(child: GradientMesh(cover: true)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.xl,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - AppSpacing.xl * 2,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: _verificationEmail != null
                            ? _VerifyEmailPanel(
                                email: _verificationEmail!,
                                onBack: () => setState(() {
                                  _verificationEmail = null;
                                  _isSignUp = false;
                                  _errorMessage = null;
                                }),
                              )
                            : Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // const EyebrowTag(label: 'MONEY, CLEARLY'),
                              const SizedBox(height: AppSpacing.xl),
                              Text(
                                'Zeno',
                                style: AppTextStyles.displayXl.copyWith(
                                  letterSpacing: -1.6,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _isSignUp
                                    ? 'Create your account to start\ntracking with intention.'
                                    : 'Welcome back. Pick up\nright where you left off.',
                                style: AppTextStyles.bodyLg.copyWith(
                                  color: AppColors.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                              _FieldLabel('Email'),
                              const SizedBox(height: AppSpacing.sm),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  hintText: 'you@example.com',
                                ),
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  if (v.isEmpty) return 'Email is required';
                                  if (!v.contains('@')) {
                                    return 'Enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _FieldLabel('Password'),
                              const SizedBox(height: AppSpacing.sm),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onFieldSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  hintText: 'At least 6 characters',
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                      color: AppColors.inkMute,
                                    ),
                                    tooltip: _obscurePassword ? 'Show' : 'Hide',
                                    onPressed:
                                        () => setState(
                                          () =>
                                              _obscurePassword =
                                                  !_obscurePassword,
                                        ),
                                  ),
                                ),
                                validator: (value) {
                                  final v = value ?? '';
                                  if (v.isEmpty) return 'Password is required';
                                  if (v.length < 6) {
                                    return 'At least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOut,
                                child:
                                    _errorMessage == null
                                        ? const SizedBox(width: double.infinity)
                                        : Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.lg,
                                          ),
                                          child: _ErrorBanner(
                                            message: _errorMessage!,
                                          ),
                                        ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              ElevatedButton(
                                onPressed: _isSubmitting ? null : _submit,
                                child:
                                    _isSubmitting
                                        ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                        : Text(
                                          _isSignUp
                                              ? 'Create account'
                                              : 'Sign in',
                                        ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Center(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      _isSignUp
                                          ? 'Already have an account?  '
                                          : "Don't have an account?  ",
                                      style: AppTextStyles.bodyMd.copyWith(
                                        color: AppColors.inkMute,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed:
                                          _isSubmitting
                                              ? null
                                              : () => setState(() {
                                                _isSignUp = !_isSignUp;
                                                _errorMessage = null;
                                              }),
                                      child: Text(
                                        _isSignUp ? 'Sign in' : 'Sign up',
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
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown after sign-up when the account needs email verification.
class _VerifyEmailPanel extends StatelessWidget {
  const _VerifyEmailPanel({required this.email, required this.onBack});

  final String email;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primarySubdued,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: const Icon(
            Icons.mark_email_unread_outlined,
            size: 28,
            color: AppColors.primaryDeep,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Check your email',
          style: AppTextStyles.displayXl.copyWith(letterSpacing: -1.6),
        ),
        const SizedBox(height: AppSpacing.md),
        Text.rich(
          TextSpan(
            style: AppTextStyles.bodyLg.copyWith(
              color: AppColors.inkSecondary,
            ),
            children: [
              const TextSpan(text: 'We sent a verification link to '),
              TextSpan(
                text: email,
                style: AppTextStyles.bodyLg.copyWith(color: AppColors.ink),
              ),
              const TextSpan(
                text: '.\nTap it to confirm, then sign in below.',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'The link expires after a while — if it says expired, sign up '
          'again to get a fresh one.',
          style: AppTextStyles.caption.copyWith(color: AppColors.inkMute),
        ),
        const SizedBox(height: AppSpacing.xxl),
        ElevatedButton(
          onPressed: onBack,
          child: const Text('Back to sign in'),
        ),
      ],
    );
  }
}

/// Small uppercase field label — quiet, editorial.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.microCap.copyWith(
        color: AppColors.inkSecondary,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.balanceCriticalBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
