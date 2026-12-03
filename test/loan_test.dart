import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/loan.dart';

void main() {
  test('known payment value', () {
    // 100000 at 12% over 60 months is about 2224.44
    expect(monthlyPayment(100000, 12, 60), closeTo(2224.44, 0.01));
  });

  test('zero rate splits evenly', () {
    expect(monthlyPayment(1200, 0, 12), 100);
  });

  test('schedule ends at zero balance', () {
    final rows = amortization(50000, 9.5, 36);
    expect(rows.length, 36);
    expect(rows.last.balance, 0);
  });

  test('invalid input throws', () {
    expect(() => monthlyPayment(0, 5, 12), throwsArgumentError);
  });

  test('totalInterest adds up the schedule', () {
    // 100000 at 12% over 60 months costs about 33466.69 in interest
    expect(totalInterest(amortization(100000, 12, 60)),
        closeTo(33466.69, 0.01));
    expect(totalInterest(amortization(1200, 0, 6)), 0);
  });

  test('scheduleCsv writes a header and one line per month', () {
    final rows = amortization(1200, 0, 3);
    final lines = scheduleCsv(rows).trim().split('\n');
    expect(lines.length, 4);
    expect(lines.first, 'month,payment,interest,principal,balance');
    expect(lines[1], '1,400.00,0.00,400.00,800.00');
    expect(lines[3], '3,400.00,0.00,400.00,0.00');
  });

  test('balanceAfter reads the balance for a month', () {
    final rows = amortization(1200, 0, 3);
    expect(balanceAfter(rows, 1), 800);
    expect(balanceAfter(rows, 3), 0);
    expect(() => balanceAfter(rows, 0), throwsArgumentError);
    expect(() => balanceAfter(rows, 4), throwsArgumentError);
  });

  test('costOfCreditPercent compares interest with the amount borrowed', () {
    final rows = amortization(100000, 12, 60);
    expect(costOfCreditPercent(100000, rows), closeTo(33.47, 0.01));
    expect(costOfCreditPercent(1200, amortization(1200, 0, 6)), 0);
  });
}
