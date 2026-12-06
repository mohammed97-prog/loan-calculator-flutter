import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/loan.dart';
import 'package:loan_calculator/repricing.dart';

void main() {
  const principal = 120000.0;
  const rate = 14.5;
  const months = 60;

  test('the schedule still pays the loan off in the same number of months', () {
    final plan = repricedSchedule(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      changeMonth: 25,
      newAnnualRatePercent: 17,
    );
    expect(plan.rows.length, months);
    expect(plan.rows.last.balance, closeTo(0, 0.01));
    expect(plan.rows.last.month, months);
  });

  test('instalments before the change stay as they were', () {
    final base = amortization(principal, rate, months);
    final plan = repricedSchedule(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      changeMonth: 25,
      newAnnualRatePercent: 17,
    );
    expect(plan.paymentBefore, closeTo(base.first.payment, 0.01));
    expect(plan.rows[0].payment, closeTo(base.first.payment, 0.01));
    expect(plan.rows[23].balance, closeTo(base[23].balance, 0.01));
  });

  test('a higher rate raises the remaining instalments and the interest', () {
    final base = amortization(principal, rate, months);
    final plan = repricedSchedule(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      changeMonth: 25,
      newAnnualRatePercent: 17,
    );
    expect(plan.paymentAfter, greaterThan(plan.paymentBefore));
    expect(plan.totalInterest, greaterThan(totalInterest(base)));
    expect(plan.extraInterest, closeTo(plan.totalInterest - totalInterest(base), 0.01));
  });

  test('the same rate leaves the loan unchanged', () {
    final base = amortization(principal, rate, months);
    final plan = repricedSchedule(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      changeMonth: 25,
      newAnnualRatePercent: rate,
    );
    expect(plan.totalInterest, closeTo(totalInterest(base), 0.01));
    expect(plan.extraInterest, closeTo(0, 0.01));
  });

  test('a change month outside the term is rejected', () {
    expect(
      () => repricedSchedule(
        principal: principal,
        annualRatePercent: rate,
        months: months,
        changeMonth: 1,
        newAnnualRatePercent: 17,
      ),
      throwsArgumentError,
    );
    expect(
      () => repricedSchedule(
        principal: principal,
        annualRatePercent: rate,
        months: months,
        changeMonth: months + 1,
        newAnnualRatePercent: 17,
      ),
      throwsArgumentError,
    );
  });
}
