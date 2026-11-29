import 'dart:math';

class ScheduleRow {
  final int month;
  final double payment;
  final double interest;
  final double principal;
  final double balance;

  const ScheduleRow(
      this.month, this.payment, this.interest, this.principal, this.balance);
}

/// Monthly payment for a fixed-rate loan.
double monthlyPayment(double principal, double annualRatePercent, int months) {
  if (principal <= 0 || months <= 0) {
    throw ArgumentError('Principal and term must be positive');
  }
  final r = annualRatePercent / 100 / 12;
  if (r == 0) return principal / months;
  return principal * r / (1 - pow(1 + r, -months));
}

List<ScheduleRow> amortization(
    double principal, double annualRatePercent, int months) {
  final payment = monthlyPayment(principal, annualRatePercent, months);
  final r = annualRatePercent / 100 / 12;
  final rows = <ScheduleRow>[];
  var balance = principal;
  for (var m = 1; m <= months; m++) {
    final interest = balance * r;
    var principalPart = payment - interest;
    if (m == months) principalPart = balance; // absorb rounding drift
    balance -= principalPart;
    rows.add(ScheduleRow(m, principalPart + interest, interest, principalPart,
        balance.abs() < 0.005 ? 0 : balance));
  }
  return rows;
}
