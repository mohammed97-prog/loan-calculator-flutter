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

/// The loan after the arrangement fee a bank takes up front, as a percentage
/// of the amount borrowed.
///
/// The fee comes out of the money handed over, so the customer receives less
/// than they borrow while repaying the whole amount, and the cost of credit is
/// measured against what they actually received rather than against the
/// amount on the contract.
class ArrangementFee {
  const ArrangementFee({
    required this.amount,
    required this.feePercent,
    required this.fee,
    required this.netProceeds,
    required this.totalInterest,
    required this.costOfCreditPercent,
  });

  final double amount;
  final double feePercent;
  final double fee;

  /// What the customer actually receives: the amount less the fee.
  final double netProceeds;
  final double totalInterest;

  /// Interest plus the fee, as a percentage of [netProceeds].
  final double costOfCreditPercent;

  /// Everything the customer pays back over the term.
  double get totalRepaid => amount + totalInterest;
}

ArrangementFee arrangementFee(
    double amount, double annualRatePercent, int months, double feePercent) {
  if (amount <= 0 || months <= 0) {
    throw ArgumentError('Principal and term must be positive');
  }
  if (feePercent < 0 || feePercent >= 100) {
    throw ArgumentError('Fee must be at least 0 and below 100 percent');
  }
  final rows = amortization(amount, annualRatePercent, months);
  final interest = totalInterest(rows);
  final fee = amount * feePercent / 100;
  final net = amount - fee;
  return ArrangementFee(
    amount: amount,
    feePercent: feePercent,
    fee: _round2(fee),
    netProceeds: _round2(net),
    totalInterest: _round2(interest),
    costOfCreditPercent: _round2((interest + fee) / net * 100),
  );
}

double _round2(double value) => (value * 100).roundToDouble() / 100;
