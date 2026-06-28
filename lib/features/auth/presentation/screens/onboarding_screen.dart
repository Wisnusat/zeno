import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/eyebrow_tag.dart';
import '../../../../shared/widgets/gradient_mesh.dart';
import '../../providers/auth_provider.dart';

/// First-run setup: collects display name + payday day, then marks
/// `onboarding_done = true`. The router then routes to `/home`.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  int _paydayDay = 1;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authRepositoryProvider).completeOnboarding(
            displayName: _nameController.text.trim(),
            paydayDay: _paydayDay,
          );
      // Refresh the onboarding gate so the router routes to /home.
      ref.invalidate(onboardingCompleteProvider);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'Could not save. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Align(
            alignment: Alignment.topCenter,
            child: GradientMesh(height: 300),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xxl,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const EyebrowTag(label: 'SET UP · 1 OF 1'),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'A few quick\ndetails',
                        style: AppTextStyles.displayLg.copyWith(
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'We use these to personalize your budget '
                        'and time your reminders.',
                        style: AppTextStyles.bodyLg.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.huge),
                      _FieldLabel('What should we call you?'),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Wisnu',
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) return 'Please enter a name';
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _FieldLabel('When do you usually get paid?'),
                      const SizedBox(height: AppSpacing.sm),
                      _PaydaySelector(
                        value: _paydayDay,
                        onChanged: (d) => setState(() => _paydayDay = d),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const _CreamNote(
                        text: 'Zeno resets your monthly view on this day, '
                            'so your balance always reflects the current pay cycle.',
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          _errorMessage!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.huge),
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Get started'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal day picker (1–31) — chips read more like the brand than a
/// system dropdown, and keep payday a one-tap choice.
class _PaydaySelector extends StatelessWidget {
  const _PaydaySelector({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 31,
        clipBehavior: Clip.none,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final day = index + 1;
          final selected = day == value;
          return GestureDetector(
            onTap: () => onChanged(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              width: 48,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: selected ? AppColors.primary : AppColors.canvasSoft,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.hairline,
                  ),
                ),
              ),
              child: Text(
                '$day',
                style: AppTextStyles.amountSm.copyWith(
                  color: selected ? AppColors.onPrimary : AppColors.inkSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Warm cream-band note — the design system's chromatic interlude.
class _CreamNote extends StatelessWidget {
  const _CreamNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.canvasCream,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.lemon),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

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
