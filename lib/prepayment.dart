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

/// The extra payment needed every month to clear the loan within
/// [targetMonths], or zero when the agreed term already fits.
///
/// The answer is found by halving the range between nothing extra and a
/// payment that clears the loan in one go, and it is rounded up to cents so
/// the target is met rather than missed by a rounding step.
double extraToFinishIn(double principal, double annualRatePercent, int months,
    int targetMonths) {
  if (targetMonths < 1) {
    throw ArgumentError('Target term must be at least one month');
  }
  if (targetMonths >= months) return 0;
  int monthsWith(double extra) =>
      payoffWithExtra(principal, annualRatePercent, months, extra).rows.length;
  if (monthsWith(0) <= targetMonths) return 0;

  var low = 0.0;
  var high = monthlyPayment(principal, annualRatePercent, months);
  while (monthsWith(high) > targetMonths && high < principal) {
    high *= 2;
  }
  for (var i = 0; i < 60; i++) {
    final mid = (low + high) / 2;
    if (monthsWith(mid) <= targetMonths) {
      high = mid;
    } else {
      low = mid;
    }
  }
  return (high * 100).ceilToDouble() / 100;
}
