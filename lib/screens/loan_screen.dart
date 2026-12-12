import 'package:flutter/material.dart';

import '../app_state.dart';
import '../format.dart';
import '../loan.dart';
import '../statement.dart';
import '../widgets/inputs.dart';

/// The loan itself: the payment, what it costs, and the month by month
/// schedule.
class LoanScreen extends StatelessWidget {
  const LoanScreen({super.key, required this.state});

  final LoanState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        List<ScheduleRow>? rows;
        ArrangementFee? fee;
        String? error;
        try {
          rows = amortization(state.loanAmount, state.annualRate, state.term);
          fee = arrangementFee(state.loanAmount, state.annualRate, state.term,
              state.arrangementFeePercent);
        } on ArgumentError catch (e) {
          error = e.message.toString();
        }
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
                  crossAxisAlignment: WrapCrossAlignment.center,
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (error != null)
              Card(
                margin: EdgeInsets.zero,
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(error),
                ),
              ),
            if (rows != null && rows.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: Stat(
                      label: 'Monthly payment',
                      value: money(rows.first.payment),
                      big: true,
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Total interest',
                      value: money(totalInterest(rows)),
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      label: 'Cost of credit',
                      value:
                          '${costOfCreditPercent(state.loanAmount, rows).toStringAsFixed(1)}%',
                    ),
                  ),
                ],
              ),
              if (fee != null) ...[
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Arrangement fee',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Banks often take a fee out of the money up front. '
                          'It is charged on the amount borrowed, so the '
                          'customer receives less than they repay, and the '
                          'cost of credit is measured against what they '
                          'actually receive.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            NumberField(
                              controller: state.arrangement,
                              label: 'Fee % of amount',
                              suffix: '%',
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Stat(
                                label: 'Net to the customer',
                                value: money(fee.netProceeds),
                              ),
                            ),
                            Expanded(
                              child: Stat(
                                label: 'Fee',
                                value: money(fee.fee),
                              ),
                            ),
                            Expanded(
                              child: Stat(
                                label: 'Cost of credit with the fee',
                                value:
                                    '${fee.costOfCreditPercent.toStringAsFixed(1)}%',
                              ),
                            ),
                          ],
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
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Year by year',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'What each year of the loan costs and what is left at '
                        'the end of it, the way the annual statement shows it.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 26,
                          columns: const [
                            DataColumn(label: Text('Year'), numeric: true),
                            DataColumn(label: Text('Instalments'),
                                numeric: true),
                            DataColumn(label: Text('Paid'), numeric: true),
                            DataColumn(label: Text('Interest'), numeric: true),
                            DataColumn(label: Text('Principal'), numeric: true),
                            DataColumn(label: Text('Balance'), numeric: true),
                          ],
                          rows: [
                            for (final year in annualSummary(rows))
                              DataRow(cells: [
                                DataCell(Text(year.year.toString())),
                                DataCell(Text(year.months.toString())),
                                DataCell(Text(money(year.payments))),
                                DataCell(Text(money(year.interest))),
                                DataCell(Text(money(year.principal))),
                                DataCell(Text(money(year.closingBalance))),
                              ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    height: 360,
                    child: SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 26,
                          columns: const [
                            DataColumn(label: Text('Month'), numeric: true),
                            DataColumn(label: Text('Payment'), numeric: true),
                            DataColumn(label: Text('Interest'), numeric: true),
                            DataColumn(label: Text('Principal'), numeric: true),
                            DataColumn(label: Text('Balance'), numeric: true),
                          ],
                          rows: [
                            for (final row in rows)
                              DataRow(cells: [
                                DataCell(Text(row.month.toString())),
                                DataCell(Text(money(row.payment))),
                                DataCell(Text(money(row.interest))),
                                DataCell(Text(money(row.principal))),
                                DataCell(Text(money(row.balance))),
                              ]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CopyBlock(
                title: 'Schedule CSV',
                subtitle: 'One line per month, for a spreadsheet.',
                text: scheduleCsv(rows),
                height: 160,
                copiedMessage: 'Schedule copied',
              ),
            ],
          ],
        );
      },
    );
  }
}
