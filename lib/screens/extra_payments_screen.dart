import 'package:flutter/material.dart';

import '../app_state.dart';
import '../format.dart';
import '../loan.dart';
import '../prepayment.dart';
import '../widgets/inputs.dart';

/// Paying a fixed extra amount every month: how much sooner the loan ends and
/// how much interest that saves.
class ExtraPaymentsScreen extends StatelessWidget {
  const ExtraPaymentsScreen({super.key, required this.state});

  final LoanState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        PayoffSummary? summary;
        String? error;
        try {
          summary = payoffWithExtra(state.loanAmount, state.annualRate,
              state.term, state.extraPerMonth);
        } on ArgumentError catch (e) {
          error = e.message.toString();
        }
        final theme = Theme.of(context);
        final baseInterest =
            summary == null ? 0.0 : totalInterest(amortization(
                state.loanAmount, state.annualRate, state.term));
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
                      controller: state.extra,
                      label: 'Extra each month',
                      width: 200,
                    ),
                    NumberField(
                      controller: state.target,
                      label: 'Finish in',
                      suffix: 'months',
                      width: 180,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Builder(builder: (context) {
                  String line;
                  try {
                    final needed = extraToFinishIn(state.loanAmount,
                        state.annualRate, state.term, state.targetMonths);
                    if (needed == 0) {
                      line = 'The agreed term already finishes within '
                          '${state.targetMonths} months, so no extra is '
                          'needed.';
                    } else {
                      final summary = payoffWithExtra(state.loanAmount,
                          state.annualRate, state.term, needed);
                      line = 'To clear the loan in ${state.targetMonths} '
                          'months, pay ${money(needed)} extra every month. '
                          'That finishes it in ${summary.rows.length} months '
                          'and saves ${money(summary.interestSaved)} of '
                          'interest.';
                    }
                  } on ArgumentError catch (e) {
                    line = e.message.toString();
                  }
                  return Text(line, style: theme.textTheme.bodyMedium);
                }),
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
            if (summary != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Stat(
                      label: 'Paid off after',
                      value: '${summary.rows.length} months',
                      big: true,
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Months saved',
                      value: '${summary.monthsSaved}',
                      color: summary.monthsSaved > 0
                          ? Colors.green.shade700
                          : null,
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Interest with the extra',
                      value: money(summary.totalInterest),
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Interest saved',
                      value: money(summary.interestSaved),
                      color: summary.interestSaved > 0
                          ? Colors.green.shade700
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Against the agreed term',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Over ${state.term} months at ${state.annualRate}% the '
                        'loan costs ${money(baseInterest)} in interest. With '
                        '${money(state.extraPerMonth)} extra every month it '
                        'costs ${money(summary.totalInterest)} and ends after '
                        '${summary.rows.length} months.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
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
