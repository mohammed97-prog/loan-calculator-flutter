import 'dart:math';

import 'loan.dart';

/// Share of monthly income taken by a loan payment, as a fraction.
/// Lenders usually cap this, for example at 0.5 for half of income.
double debtBurdenRatio(double monthlyPayment, double monthlyIncome) {
  if (monthlyIncome <= 0) {
    throw ArgumentError('Monthly income must be positive');
  }
  if (monthlyPayment < 0) {
    throw ArgumentError('Monthly payment cannot be negative');
  }
  return monthlyPayment / monthlyIncome;
}

/// True when the payment fits inside [maxRatio] of [monthlyIncome].
bool isAffordable(double monthlyPayment, double monthlyIncome,
        {double maxRatio = 0.5}) =>
    debtBurdenRatio(monthlyPayment, monthlyIncome) <= maxRatio;

/// Largest loan whose monthly payment stays within [maxRatio] of
/// [monthlyIncome]. This is the payment formula in `loan.dart` solved for the
/// amount instead of the payment.
double maxLoanForIncome({
  required double monthlyIncome,
  required double annualRatePercent,
  required int months,
  double maxRatio = 0.5,
}) {
  if (monthlyIncome <= 0) {
    throw ArgumentError('Monthly income must be positive');
  }
  if (months <= 0) {
    throw ArgumentError('Term must be positive');
  }
  if (maxRatio <= 0 || maxRatio > 1) {
    throw ArgumentError('Ratio must be above 0 and at most 1');
  }
  final payment = monthlyIncome * maxRatio;
  final r = annualRatePercent / 100 / 12;
  if (r == 0) return payment * months;
  return payment * (1 - pow(1 + r, -months)) / r;
}

/// The loan amount the customer asked for, with the payment it needs and how
/// much of their income that takes. Null when the loan does not fit.
class AffordabilityCheck {
  AffordabilityCheck({
    required this.amount,
    required this.monthlyPayment,
    required this.ratio,
    required this.maxRatio,
    required this.maxAmount,
  });

  final double amount;
  final double monthlyPayment;
  final double ratio;
  final double maxRatio;
  final double maxAmount;

  bool get fits => ratio <= maxRatio;
}

/// Checks a requested amount against income at [maxRatio].
AffordabilityCheck checkAffordability({
  required double amount,
  required double monthlyIncome,
  required double annualRatePercent,
  required int months,
  double maxRatio = 0.5,
}) {
  final payment = monthlyPayment(amount, annualRatePercent, months);
  return AffordabilityCheck(
    amount: amount,
    monthlyPayment: payment,
    ratio: debtBurdenRatio(payment, monthlyIncome),
    maxRatio: maxRatio,
    maxAmount: maxLoanForIncome(
      monthlyIncome: monthlyIncome,
      annualRatePercent: annualRatePercent,
      months: months,
      maxRatio: maxRatio,
    ),
  );
}

/// Payment on the same loan if the rate rose by [extraPoints] percentage
/// points.
double stressedPayment({
  required double amount,
  required double annualRatePercent,
  required int months,
  double extraPoints = 3,
}) {
  if (extraPoints < 0) {
    throw ArgumentError('Rate rise cannot be negative');
  }
  return monthlyPayment(amount, annualRatePercent + extraPoints, months);
}

/// The requested loan checked again at a higher rate: the payment after the
/// rise, its share of income, and the largest loan the income would still
/// support at that rate.
class StressCheck {
  StressCheck({
    required this.extraPoints,
    required this.monthlyPayment,
    required this.ratio,
    required this.maxRatio,
    required this.maxAmount,
  });

  final double extraPoints;
  final double monthlyPayment;
  final double ratio;
  final double maxRatio;
  final double maxAmount;

  bool get fits => ratio <= maxRatio;
}

/// Tests a requested amount against a rate rise, the way a lender checks that
/// a borrower could still pay if the rate moved.
StressCheck checkStressedAffordability({
  required double amount,
  required double monthlyIncome,
  required double annualRatePercent,
  required int months,
  double maxRatio = 0.5,
  double extraPoints = 3,
}) {
  final payment = stressedPayment(
    amount: amount,
    annualRatePercent: annualRatePercent,
    months: months,
    extraPoints: extraPoints,
  );
  return StressCheck(
    extraPoints: extraPoints,
    monthlyPayment: payment,
    ratio: debtBurdenRatio(payment, monthlyIncome),
    maxRatio: maxRatio,
    maxAmount: maxLoanForIncome(
      monthlyIncome: monthlyIncome,
      annualRatePercent: annualRatePercent + extraPoints,
      months: months,
      maxRatio: maxRatio,
    ),
  );
}
