import 'loan.dart';

/// One loan year of the schedule: what the borrower paid, how much of it was
/// interest, how much paid the loan down and what was still owed at the end.
///
/// The first year starts with the first instalment, so a 30 month loan gives
/// years of 12, 12 and 6 instalments. This is the summary a bank prints on the
/// annual statement for a loan.
class YearSummary {
  const YearSummary({
    required this.year,
    required this.months,
    required this.payments,
    required this.interest,
    required this.principal,
    required this.closingBalance,
  });

  /// Year of the loan, 1 for the first twelve instalments.
  final int year;

  /// Number of instalments in this year.
  final int months;

  final double payments;
  final double interest;
  final double principal;

  /// Balance still owed after the last instalment of the year.
  final double closingBalance;
}

/// Groups [rows] into loan years of up to twelve instalments each.
List<YearSummary> annualSummary(List<ScheduleRow> rows) {
  if (rows.isEmpty) return const [];
  final years = <YearSummary>[];
  var year = 1;
  var months = 0;
  var payments = 0.0;
  var interest = 0.0;
  var principal = 0.0;
  var closingBalance = 0.0;

  void close() {
    years.add(YearSummary(
      year: year,
      months: months,
      payments: _round2(payments),
      interest: _round2(interest),
      principal: _round2(principal),
      closingBalance: _round2(closingBalance),
    ));
  }

  for (final row in rows) {
    final rowYear = (row.month - 1) ~/ 12 + 1;
    if (rowYear != year) {
      close();
      year = rowYear;
      months = 0;
      payments = 0;
      interest = 0;
      principal = 0;
    }
    months += 1;
    payments += row.payment;
    interest += row.interest;
    principal += row.principal;
    closingBalance = row.balance;
  }
  close();
  return years;
}

double _round2(double value) => (value * 100).roundToDouble() / 100;
