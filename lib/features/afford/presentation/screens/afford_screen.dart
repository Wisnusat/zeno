import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/enums/transaction_type.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../goals/presentation/screens/goal_form_sheet.dart';
import '../../../transactions/presentation/widgets/custom_numpad.dart';
import '../../../transactions/presentation/widgets/record_transaction_sheet.dart';
import '../../providers/affordability_provider.dart';
import '../widgets/save_up_plan_card.dart';
import '../widgets/verdict_card.dart';

/// "Can I afford this?" — type a price, get an instant honest verdict with
/// consequences and a path forward.
class AffordScreen extends ConsumerStatefulWidget {
  const AffordScreen({super.key});

  @override
  ConsumerState<AffordScreen> createState() => _AffordScreenState();
}

class _AffordScreenState extends ConsumerState<AffordScreen> {
  final _nameController = TextEditingController();
  int _price = 0;
  int _debouncedPrice = 0;
  int _selectedPlan = 0; // 0 = comfortable, 1 = faster
  Timer? _debounce;

  @override
  void dispose() {
    _nameController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _setPrice(int Function(int) update) {
    setState(() => _price = update(_price).clamp(0, AppConstants.maxAmountIdr));
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _debouncedPrice = _price;
          _selectedPlan = 0; // reset selection when the plan changes
        });
      }
    });
  }

  void _recordPurchase(int price) {
    RecordTransactionSheet.show(
      context,
      ref,
      type: TransactionType.expense,
      amountIdr: price,
      note: _nameController.text.trim(),
    );
  }

  void _startGoal(Affordability result) {
    final plan = (_selectedPlan == 1 && result.planB != null)
        ? result.planB
        : result.planA;
    GoalFormSheet.show(
      context,
      prefill: GoalPrefill(
        name: _nameController.text.trim(),
        targetAmountIdr: _debouncedPrice,
        monthlyTargetIdr: plan?.monthlyIdr,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _debouncedPrice > 0
        ? ref.watch(affordabilityProvider(_debouncedPrice))
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Can I afford this?')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              children: [
                _label('Item name (optional)'),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Nike Air Max',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Price'),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _price.formatIDR,
                  style: AppTextStyles.amountDisplay.copyWith(
                    color: _price == 0 ? AppColors.inkMute : AppColors.ink,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                if (result != null) ...[
                  if (result.needsBalanceSetup)
                    _Note(
                      text: 'Set your current balance so Zeno can give you '
                          'an accurate answer. Add some income first.',
                    )
                  else ...[
                    if (result.confirmLargePrice)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _Note(
                          text: 'You entered ${_debouncedPrice.displayIDR} — '
                              'is that right?',
                        ),
                      ),
                    VerdictCard(result: result),
                    const SizedBox(height: AppSpacing.xl),
                    if (!result.isSafe)
                      SaveUpPlanCard(
                        result: result,
                        selectedIndex: _selectedPlan,
                        onSelect: (i) => setState(() => _selectedPlan = i),
                        onStartGoal: () => _startGoal(result),
                      ),
                  ],
                ],
              ],
            ),
          ),
          // Numpad + primary action pinned to the bottom.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              children: [
                CustomNumpad(
                  onDigit: (d) => _setPrice((p) => p * 10 + d),
                  onThousands: () => _setPrice((p) => p == 0 ? 0 : p * 1000),
                  onBackspace: () => _setPrice((p) => p ~/ 10),
                ),
                if (result != null && !result.needsBalanceSetup) ...[
                  const SizedBox(height: AppSpacing.sm),
                  // One action under the numpad. Safe → record the purchase;
                  // otherwise → buy anyway (saving lives in the card header).
                  SizedBox(
                    width: double.infinity,
                    child: result.isSafe
                        ? ElevatedButton(
                            onPressed: () => _recordPurchase(_debouncedPrice),
                            child: const Text('Record purchase'),
                          )
                        : OutlinedButton(
                            onPressed: () => _recordPurchase(_debouncedPrice),
                            child: const Text('Buy anyway'),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ],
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

class _Note extends StatelessWidget {
  const _Note({required this.text});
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
      child: Text(text,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.ink)),
    );
  }
}
