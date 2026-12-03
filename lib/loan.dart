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

/// Balance still owed after the payment of [month] (1 based).
double balanceAfter(List<ScheduleRow> rows, int month) {
  if (month < 1 || month > rows.length) {
    throw ArgumentError('Month must be between 1 and ${rows.length}');
  }
  return rows[month - 1].balance;
}

/// Total interest as a percentage of the amount borrowed.
double costOfCreditPercent(double principal, List<ScheduleRow> rows) =>
    totalInterest(rows) / principal * 100;

/// Total interest paid over a schedule.
double totalInterest(List<ScheduleRow> rows) =>
    rows.fold(0.0, (sum, row) => sum + row.interest);

/// The schedule as CSV: month,payment,interest,principal,balance.
String scheduleCsv(List<ScheduleRow> rows) {
  final buffer = StringBuffer('month,payment,interest,principal,balance\n');
  for (final row in rows) {
    buffer.writeln('${row.month},${row.payment.toStringAsFixed(2)},'
        '${row.interest.toStringAsFixed(2)},'
        '${row.principal.toStringAsFixed(2)},'
        '${row.balance.toStringAsFixed(2)}');
  }
  return buffer.toString();
}
