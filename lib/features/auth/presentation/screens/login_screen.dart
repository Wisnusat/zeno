import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
        await repo.signUp(email: email, password: password);
      } else {
        await repo.signInWithEmail(email: email, password: password);
      }
      // No manual navigation — the router redirect reacts to auth state.
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _errorMessage = _friendlyAuthError(e));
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
                        child: Form(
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

/// Maps common [FirebaseAuthException] codes to friendly copy.
String _friendlyAuthError(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Email or password is incorrect.';
    case 'invalid-email':
      return 'That email address looks invalid.';
    case 'email-already-in-use':
      return 'That email is already registered. Try signing in.';
    case 'weak-password':
      return 'Password is too weak — use at least 6 characters.';
    case 'network-request-failed':
      return 'You appear to be offline. Check your connection.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a moment and try again.';
    default:
      return e.message ?? 'Authentication failed (${e.code}).';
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
