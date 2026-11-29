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
}
