import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/thousands_input_formatter.dart';
import '../../../home/providers/home_data_providers.dart';

/// Pre-fill payload (e.g. from the "Can I Afford This?" flow).
class GoalPrefill {
  const GoalPrefill({this.name, this.targetAmountIdr, this.monthlyTargetIdr});
  final String? name;
  final int? targetAmountIdr;
  final int? monthlyTargetIdr;
}

const _emojis = ['🎯', '✈️', '🏠', '🚗', '📱', '🎓', '💍', '🎁', '🏖️', '💻'];

/// Bottom sheet to create a new saving goal.
class GoalFormSheet extends ConsumerStatefulWidget {
  const GoalFormSheet({super.key, this.prefill});

  final GoalPrefill? prefill;

  static Future<void> show(
    BuildContext context, {
    GoalPrefill? prefill,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.canvas,
      builder: (_) => GoalFormSheet(prefill: prefill),
    );
  }

  @override
  ConsumerState<GoalFormSheet> createState() => _GoalFormSheetState();
}

class _GoalFormSheetState extends ConsumerState<GoalFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _monthlyController = TextEditingController();

  String _emoji = '🎯';
  DateTime? _deadline;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.prefill;
    if (p != null) {
      if (p.name != null) _nameController.text = p.name!;
      if (p.targetAmountIdr != null) {
        _targetController.text = _thousands.format(p.targetAmountIdr);
      }
      if (p.monthlyTargetIdr != null) {
        _monthlyController.text = _thousands.format(p.monthlyTargetIdr);
      }
    }
  }

  final _thousands = NumberFormat.decimalPattern('id_ID');

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _monthlyController.dispose();
    super.dispose();
  }

  int _parse(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime(now.year, now.month + 6),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final target = _parse(_targetController.text);
    var monthly = _parse(_monthlyController.text);
    if (monthly <= 0) monthly = (target / 12).ceil();

    setState(() => _saving = true);
    await ref.read(goalRepositoryProvider).insertGoal(
          userId: userId,
          name: _nameController.text.trim(),
          targetAmountIdr: target,
          monthlyTargetIdr: monthly,
          deadline: _deadline,
          emoji: _emoji,
        );
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New saving goal', style: AppTextStyles.headingSm),
              const SizedBox(height: AppSpacing.lg),
              _label('Pick an icon'),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _emojis.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final e = _emojis[i];
                    final selected = e == _emoji;
                    return GestureDetector(
                      onTap: () => setState(() => _emoji = e),
                      child: Container(
                        width: 44,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          color: selected
                              ? AppColors.primarySubdued
                              : AppColors.canvasSoft,
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.hairline,
                            ),
                          ),
                        ),
                        child: Text(e, style: const TextStyle(fontSize: 18)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _label('What are you saving for?'),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'e.g. New laptop'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Give it a name' : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              _label('Target amount'),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _targetController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  ThousandsInputFormatter(maxValue: AppConstants.maxAmountIdr),
                ],
                decoration: const InputDecoration(
                  prefixText: 'Rp ',
                  hintText: '0',
                ),
                validator: (v) =>
                    _parse(v ?? '') <= 0 ? 'Enter an amount above 0' : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              _label('Monthly target (reserved from daily budget)'),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _monthlyController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  ThousandsInputFormatter(maxValue: AppConstants.maxAmountIdr),
                ],
                decoration: const InputDecoration(
                  prefixText: 'Rp ',
                  hintText: 'Auto (target ÷ 12)',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              InkWell(
                onTap: _pickDeadline,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      const Icon(Icons.flag_outlined,
                          size: 18, color: AppColors.inkSecondary),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _deadline == null
                            ? 'Add a deadline (optional)'
                            : 'Deadline: ${_deadline!.toString().split(' ').first}',
                        style: AppTextStyles.bodyMd,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Create goal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text.toUpperCase(),
        style: AppTextStyles.microCap.copyWith(
          color: AppColors.inkSecondary,
          letterSpacing: 0.6,
        ),
      );
}
