import 'loan.dart';

/// A schedule where the rate changes once during the term.
class RepricedSchedule {
  const RepricedSchedule({
    required this.rows,
    required this.paymentBefore,
    required this.paymentAfter,
    required this.totalInterest,
    required this.extraInterest,
  });

  final List<ScheduleRow> rows;
  final double paymentBefore;
  final double paymentAfter;
  final double totalInterest;

  /// Extra interest over a loan that kept the first rate for the whole term.
  final double extraInterest;
}

/// Schedule for a loan repriced at [changeMonth]: the instalments before that
/// month stay as agreed, and the balance left at that point is spread over the
/// months that remain at [newAnnualRatePercent].
RepricedSchedule repricedSchedule({
  required double principal,
  required double annualRatePercent,
  required int months,
  required int changeMonth,
  required double newAnnualRatePercent,
}) {
  if (changeMonth < 2 || changeMonth > months) {
    throw ArgumentError('Change month must be between 2 and $months');
  }
  if (newAnnualRatePercent < 0) {
    throw ArgumentError('Rate cannot be negative');
  }
  final base = amortization(principal, annualRatePercent, months);
  final before = base.take(changeMonth - 1).toList();
  final balance = before.isEmpty ? principal : before.last.balance;
  final remainingMonths = months - changeMonth + 1;
  final after = amortization(balance, newAnnualRatePercent, remainingMonths);
  final rows = [
    ...before,
    for (final row in after)
      ScheduleRow(
        row.month + changeMonth - 1,
        row.payment,
        row.interest,
        row.principal,
        row.balance,
      ),
  ];
  final total = rows.fold(0.0, (sum, row) => sum + row.interest);
  return RepricedSchedule(
    rows: rows,
    paymentBefore: before.isEmpty ? 0 : before.first.payment,
    paymentAfter: after.first.payment,
    totalInterest: total,
    extraInterest: total - totalInterest(base),
  );
}
