import 'loan.dart';

/// What it costs to pay a loan off early after a number of paid instalments.
class SettlementQuote {
  const SettlementQuote({
    required this.paidMonths,
    required this.outstanding,
    required this.fee,
    required this.total,
    required this.interestSaved,
  });

  final int paidMonths;

  /// Principal still owed after the instalments already paid.
  final double outstanding;

  /// Early settlement charge, a percentage of [outstanding].
  final double fee;

  /// Amount the customer pays to close the loan today.
  final double total;

  /// Interest on the instalments that will no longer be paid.
  final double interestSaved;
}

/// Settlement figure for a loan paid off after [paidMonths] instalments.
///
/// The outstanding principal comes from the normal schedule, so the quote and
/// the schedule always agree. [feePercent] is the early settlement charge the
/// bank applies, as a percentage of the outstanding principal.
SettlementQuote settlementQuote({
  required double principal,
  required double annualRatePercent,
  required int months,
  required int paidMonths,
  double feePercent = 0,
}) {
  if (paidMonths < 1 || paidMonths >= months) {
    throw ArgumentError('Paid months must be between 1 and ${months - 1}');
  }
  if (feePercent < 0) {
    throw ArgumentError('Fee cannot be negative');
  }
  final rows = amortization(principal, annualRatePercent, months);
  final outstanding = balanceAfter(rows, paidMonths);
  final fee = outstanding * feePercent / 100;
  final remaining = rows.skip(paidMonths);
  final interestSaved =
      remaining.fold(0.0, (sum, row) => sum + row.interest);
  return SettlementQuote(
    paidMonths: paidMonths,
    outstanding: outstanding,
    fee: fee,
    total: outstanding + fee,
    interestSaved: interestSaved,
  );
}
