import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/prepayment.dart';

void main() {
  test('extra payment shortens the schedule', () {
    final result = payoffWithExtra(50000, 9.5, 36, 200);
    expect(result.rows.length, lessThan(36));
    expect(result.rows.last.balance, 0);
    expect(result.monthsSaved, 36 - result.rows.length);
  });

  test('extra payment saves interest', () {
    final result = payoffWithExtra(100000, 12, 60, 500);
    expect(result.interestSaved, greaterThan(0));
    expect(result.totalInterest,
        closeTo(result.rows.fold(0.0, (s, r) => s + r.interest), 0.001));
  });

  test('zero extra matches the normal schedule length', () {
    final result = payoffWithExtra(1200, 0, 12, 0);
    expect(result.rows.length, 12);
    expect(result.interestSaved, closeTo(0, 0.001));
  });

  test('negative extra is rejected', () {
    expect(() => payoffWithExtra(1000, 5, 12, -10), throwsArgumentError);
  });
}
