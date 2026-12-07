import 'package:flutter/material.dart';

import '../app_state.dart';
import '../format.dart';
import '../repricing.dart';
import '../settlement.dart';
import '../widgets/inputs.dart';

/// Two things the bank does to a running loan: a rate change part way through
/// the term, and the figure to close the loan early.
class SettlementScreen extends StatelessWidget {
  const SettlementScreen({super.key, required this.state});

  final LoanState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        RepricedSchedule? repriced;
        String? repriceError;
        try {
          repriced = repricedSchedule(
            principal: state.loanAmount,
            annualRatePercent: state.annualRate,
            months: state.term,
            changeMonth: state.repriceMonth,
            newAnnualRatePercent: state.repricedRate,
          );
        } on ArgumentError catch (e) {
          repriceError = e.message.toString();
        }

        SettlementQuote? quote;
        String? settlementError;
        try {
          quote = settlementQuote(
            principal: state.loanAmount,
            annualRatePercent: state.annualRate,
            months: state.term,
            paidMonths: state.paid,
            feePercent: state.fee,
          );
        } on ArgumentError catch (e) {
          settlementError = e.message.toString();
        }

        final theme = Theme.of(context);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rate change', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'The instalments before the change stay as agreed, and '
                      'the balance left is spread over the months that remain '
                      'at the new rate.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        NumberField(
                          controller: state.changeMonth,
                          label: 'Change in month',
                          width: 190,
                        ),
                        NumberField(
                          controller: state.newRate,
                          label: 'New annual rate',
                          suffix: '%',
                          width: 190,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (repriceError != null)
                      Text(repriceError,
                          style: TextStyle(color: theme.colorScheme.error))
                    else if (repriced != null)
                      Row(
                        children: [
                          Expanded(
                            child: Stat(
                              label: 'Payment before',
                              value: money(repriced.paymentBefore),
                            ),
                          ),
                          Expanded(
                            child: Stat(
                              label: 'Payment after',
                              value: money(repriced.paymentAfter),
                              big: true,
                            ),
                          ),
                          Expanded(
                            child: Stat(
                              label: 'Total interest',
                              value: money(repriced.totalInterest),
                            ),
                          ),
                          Expanded(
                            child: Stat(
                              label: 'Extra against the first rate',
                              value: money(repriced.extraInterest),
                              color: repriced.extraInterest > 0
                                  ? theme.colorScheme.error
                                  : null,
                            ),
                          ),
                        ],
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Early settlement',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'What the customer pays to close the loan today: the '
                      'principal still owed plus the early settlement charge.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        NumberField(
                          controller: state.paidMonths,
                          label: 'Instalments paid',
                          width: 190,
                        ),
                        NumberField(
                          controller: state.feePercent,
                          label: 'Settlement fee',
                          suffix: '%',
                          width: 190,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (settlementError != null)
                      Text(settlementError,
                          style: TextStyle(color: theme.colorScheme.error))
                    else if (quote != null)
                      Row(
                        children: [
                          Expanded(
                            child: Stat(
                              label: 'Principal outstanding',
                              value: money(quote.outstanding),
                            ),
                          ),
                          Expanded(
                            child: Stat(
                              label: 'Settlement fee',
                              value: money(quote.fee),
                            ),
                          ),
                          Expanded(
                            child: Stat(
                              label: 'Paid to close today',
                              value: money(quote.total),
                              big: true,
                            ),
                          ),
                          Expanded(
                            child: Stat(
                              label: 'Interest no longer paid',
                              value: money(quote.interestSaved),
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
