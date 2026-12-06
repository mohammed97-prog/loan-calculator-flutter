import 'package:loan_calculator/affordability.dart';
import 'package:loan_calculator/loan.dart';
import 'package:loan_calculator/settlement.dart';

void main() {
  const amount = 250000.0;
  const rate = 15.5;
  const months = 84;

  final payment = monthlyPayment(amount, rate, months);
  final rows = amortization(amount, rate, months);
  print('Monthly payment: ${payment.toStringAsFixed(2)}');
  print('Total interest: ${totalInterest(rows).toStringAsFixed(2)}');
  print('Cost of credit: '
      '${costOfCreditPercent(amount, rows).toStringAsFixed(2)}% of the loan');

  final quote = settlementQuote(
    principal: amount,
    annualRatePercent: rate,
    months: months,
    paidMonths: 36,
    feePercent: 1,
  );
  print('');
  print('Settlement after 36 instalments: '
      '${quote.total.toStringAsFixed(2)} '
      '(book value ${quote.outstanding.toStringAsFixed(2)} plus a fee of '
      '${quote.fee.toStringAsFixed(2)})');
  print('Interest saved by settling: '
      '${quote.interestSaved.toStringAsFixed(2)}');

  final check = checkAffordability(
    amount: amount,
    monthlyIncome: 30000,
    annualRatePercent: rate,
    months: months,
  );
  print('');
  print('The payment takes ${(check.ratio * 100).toStringAsFixed(1)}% of a '
      '30000 income, fits the 50% limit: ${check.fits}');
  print('Largest loan on that income: '
      '${check.maxAmount.toStringAsFixed(2)}');
}
