import 'loan.dart';

class PayoffSummary {
  final List<ScheduleRow> rows;
  final double totalInterest;
  final int monthsSaved;
  final double interestSaved;

  const PayoffSummary(
      this.rows, this.totalInterest, this.monthsSaved, this.interestSaved);
}

/// Schedule with a fixed extra amount added to every monthly payment.
/// Compares against the normal schedule to report months and interest saved.
PayoffSummary payoffWithExtra(double principal, double annualRatePercent,
    int months, double extraPerMonth) {
  if (extraPerMonth < 0) {
    throw ArgumentError('Extra payment cannot be negative');
  }
  final payment = monthlyPayment(principal, annualRatePercent, months);
  final r = annualRatePercent / 100 / 12;
  final rows = <ScheduleRow>[];
  var balance = principal;
  var totalInterest = 0.0;
  var m = 1;
  while (balance > 0.005) {
    final interest = balance * r;
    var principalPart = payment - interest + extraPerMonth;
    if (principalPart > balance) principalPart = balance;
    balance -= principalPart;
    totalInterest += interest;
    rows.add(ScheduleRow(m, principalPart + interest, interest, principalPart,
        balance.abs() < 0.005 ? 0 : balance));
    m++;
  }
  final base = amortization(principal, annualRatePercent, months);
  final baseInterest =
      base.fold(0.0, (sum, row) => sum + row.interest);
  return PayoffSummary(rows, totalInterest, months - rows.length,
      baseInterest - totalInterest);
}
