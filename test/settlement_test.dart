import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/loan.dart';
import 'package:loan_calculator/settlement.dart';

void main() {
  const principal = 120000.0;
  const rate = 14.5;
  const months = 60;

  test('outstanding principal matches the schedule', () {
    final rows = amortization(principal, rate, months);
    final quote = settlementQuote(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      paidMonths: 24,
    );
    expect(quote.outstanding, closeTo(balanceAfter(rows, 24), 0.01));
  });

  test('the fee is added to the amount due', () {
    final quote = settlementQuote(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      paidMonths: 24,
      feePercent: 1.5,
    );
    expect(quote.fee, closeTo(quote.outstanding * 0.015, 0.01));
    expect(quote.total, closeTo(quote.outstanding + quote.fee, 0.01));
  });

  test('interest saved is the interest of the unpaid instalments', () {
    final rows = amortization(principal, rate, months);
    final quote = settlementQuote(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      paidMonths: 24,
    );
    final remaining = rows.skip(24).fold(0.0, (sum, row) => sum + row.interest);
    expect(quote.interestSaved, closeTo(remaining, 0.01));
    expect(quote.interestSaved, greaterThan(0));
  });

  test('settling later leaves less to pay', () {
    final early = settlementQuote(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      paidMonths: 12,
    );
    final late = settlementQuote(
      principal: principal,
      annualRatePercent: rate,
      months: months,
      paidMonths: 48,
    );
    expect(late.outstanding, lessThan(early.outstanding));
    expect(late.interestSaved, lessThan(early.interestSaved));
  });

  test('a paid month outside the term is rejected', () {
    expect(
      () => settlementQuote(
        principal: principal,
        annualRatePercent: rate,
        months: months,
        paidMonths: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => settlementQuote(
        principal: principal,
        annualRatePercent: rate,
        months: months,
        paidMonths: months,
      ),
      throwsArgumentError,
    );
  });

  test('a negative fee is rejected', () {
    expect(
      () => settlementQuote(
        principal: principal,
        annualRatePercent: rate,
        months: months,
        paidMonths: 6,
        feePercent: -1,
      ),
      throwsArgumentError,
    );
  });
}
