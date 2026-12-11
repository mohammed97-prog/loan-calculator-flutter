import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/affordability.dart';
import 'package:loan_calculator/loan.dart';

void main() {
  test('debt burden ratio compares the payment with income', () {
    expect(debtBurdenRatio(2000, 8000), closeTo(0.25, 0.0001));
    expect(debtBurdenRatio(0, 8000), 0);
    expect(() => debtBurdenRatio(100, 0), throwsArgumentError);
    expect(() => debtBurdenRatio(-1, 5000), throwsArgumentError);
  });

  test('isAffordable uses half of income by default', () {
    expect(isAffordable(4000, 8000), isTrue);
    expect(isAffordable(4001, 8000), isFalse);
    expect(isAffordable(3600, 8000, maxRatio: 0.45), isTrue);
    expect(isAffordable(4000, 8000, maxRatio: 0.45), isFalse);
  });

  test('maxLoanForIncome gives a loan whose payment is the cap', () {
    final amount = maxLoanForIncome(
        monthlyIncome: 10000, annualRatePercent: 12, months: 60);
    expect(monthlyPayment(amount, 12, 60), closeTo(5000, 0.01));
    expect(amount, closeTo(224775.49, 0.5));
  });

  test('maxLoanForIncome at zero rate is payment times term', () {
    expect(
      maxLoanForIncome(
          monthlyIncome: 6000, annualRatePercent: 0, months: 12),
      36000,
    );
  });

  test('a shorter term buys less with the same income', () {
    final long = maxLoanForIncome(
        monthlyIncome: 10000, annualRatePercent: 12, months: 84);
    final short = maxLoanForIncome(
        monthlyIncome: 10000, annualRatePercent: 12, months: 36);
    expect(long, greaterThan(short));
  });

  test('invalid income, term or ratio is rejected', () {
    expect(
      () => maxLoanForIncome(
          monthlyIncome: 0, annualRatePercent: 10, months: 12),
      throwsArgumentError,
    );
    expect(
      () => maxLoanForIncome(
          monthlyIncome: 5000, annualRatePercent: 10, months: 0),
      throwsArgumentError,
    );
    expect(
      () => maxLoanForIncome(
          monthlyIncome: 5000,
          annualRatePercent: 10,
          months: 12,
          maxRatio: 1.2),
      throwsArgumentError,
    );
  });

  test('checkAffordability reports the payment, the ratio and the ceiling', () {
    final check = checkAffordability(
      amount: 200000,
      monthlyIncome: 10000,
      annualRatePercent: 12,
      months: 60,
    );
    expect(check.monthlyPayment, closeTo(4448.89, 0.01));
    expect(check.ratio, closeTo(0.4449, 0.0001));
    expect(check.fits, isTrue);
    expect(check.maxAmount, greaterThan(check.amount));

    final tooBig = checkAffordability(
      amount: 300000,
      monthlyIncome: 10000,
      annualRatePercent: 12,
      months: 60,
    );
    expect(tooBig.fits, isFalse);
    expect(tooBig.ratio, greaterThan(0.5));
  });

  test('a rate rise lifts the payment on the same loan', () {
    final base = monthlyPayment(200000, 12, 60);
    final stressed =
        stressedPayment(amount: 200000, annualRatePercent: 12, months: 60);
    expect(stressed, greaterThan(base));
    expect(stressed, closeTo(monthlyPayment(200000, 15, 60), 0.001));
    expect(
        () => stressedPayment(
            amount: 200000, annualRatePercent: 12, months: 60, extraPoints: -1),
        throwsArgumentError);
  });

  test('the stress check says whether the payment still fits', () {
    final check = checkStressedAffordability(
        amount: 200000,
        monthlyIncome: 12000,
        annualRatePercent: 12,
        months: 60);
    expect(check.extraPoints, 3);
    expect(check.ratio, closeTo(check.monthlyPayment / 12000, 1e-9));
    expect(check.fits, isTrue);

    final tight = checkStressedAffordability(
        amount: 200000,
        monthlyIncome: 6000,
        annualRatePercent: 12,
        months: 60);
    expect(tight.fits, isFalse);
    expect(
        tight.maxAmount,
        lessThan(maxLoanForIncome(
            monthlyIncome: 6000, annualRatePercent: 12, months: 60)));
  });
}
