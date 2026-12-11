import 'package:flutter/material.dart';

import '../affordability.dart';
import '../app_state.dart';
import '../format.dart';
import '../widgets/inputs.dart';

/// Whether the payment fits the customer's income, and how much loan the
/// income supports.
class AffordabilityScreen extends StatelessWidget {
  const AffordabilityScreen({super.key, required this.state});

  final LoanState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        AffordabilityCheck? check;
        StressCheck? stress;
        String? error;
        try {
          final ratio = state.maxRatio <= 0 || state.maxRatio > 1
              ? 0.5
              : state.maxRatio;
          check = checkAffordability(
            amount: state.loanAmount,
            monthlyIncome: state.monthlyIncome,
            annualRatePercent: state.annualRate,
            months: state.term,
            maxRatio: ratio,
          );
          stress = checkStressedAffordability(
            amount: state.loanAmount,
            monthlyIncome: state.monthlyIncome,
            annualRatePercent: state.annualRate,
            months: state.term,
            maxRatio: ratio,
          );
        } on ArgumentError catch (e) {
          error = e.message.toString();
        }
        final theme = Theme.of(context);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    NumberField(
                        controller: state.income, label: 'Monthly income'),
                    NumberField(
                        controller: state.amount, label: 'Loan amount'),
                    NumberField(
                      controller: state.rate,
                      label: 'Annual rate',
                      suffix: '%',
                      width: 180,
                    ),
                    NumberField(
                      controller: state.months,
                      label: 'Term',
                      suffix: 'months',
                      width: 180,
                    ),
                    NumberField(
                      controller: state.ratio,
                      label: 'Most of income allowed',
                      suffix: '%',
                      width: 200,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (error != null)
              Card(
                margin: EdgeInsets.zero,
                color: theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(error),
                ),
              ),
            if (check != null) ...[
              Card(
                margin: EdgeInsets.zero,
                color: check.fits
                    ? Colors.green.shade50
                    : theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        check.fits ? Icons.check_circle : Icons.error_outline,
                        color: check.fits
                            ? Colors.green.shade700
                            : theme.colorScheme.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          check.fits
                              ? 'The payment fits inside ${percent(check.maxRatio)} '
                                  'of income.'
                              : 'The payment takes ${percent(check.ratio)} of '
                                  'income, above the ${percent(check.maxRatio)} '
                                  'limit.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Stat(
                      label: 'Monthly payment',
                      value: money(check.monthlyPayment),
                      big: true,
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Share of income',
                      value: percent(check.ratio),
                      color: check.fits
                          ? Colors.green.shade700
                          : theme.colorScheme.error,
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Largest loan that fits',
                      value: money(check.maxAmount),
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Largest payment allowed',
                      value: money(state.monthlyIncome * check.maxRatio),
                    ),
                  ),
                ],
              ),
              if (stress != null) ...[
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  color: stress.fits
                      ? null
                      : theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'If the rate rose by ${stress.extraPoints} points',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Stat(
                                label: 'Payment then',
                                value: money(stress.monthlyPayment),
                              ),
                            ),
                            Expanded(
                              child: Stat(
                                label: 'Share of income',
                                value: percent(stress.ratio),
                                color: stress.fits
                                    ? null
                                    : theme.colorScheme.error,
                              ),
                            ),
                            Expanded(
                              child: Stat(
                                label: 'Largest loan that still fits',
                                value: money(stress.maxAmount),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stress.fits
                              ? 'The payment still fits inside '
                                  '${percent(stress.maxRatio)} of income at '
                                  'that rate.'
                              : 'At that rate the payment takes '
                                  '${percent(stress.ratio)} of income, above '
                                  'the ${percent(stress.maxRatio)} limit.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'The debt burden ratio is the payment divided by monthly '
                    'income. Lenders cap it, often at half of income. The '
                    'largest loan is the payment formula solved for the amount '
                    'at the same rate and term. The stress line prices the same '
                    'loan three points higher, which is the check a lender runs '
                    'before agreeing the rate.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
