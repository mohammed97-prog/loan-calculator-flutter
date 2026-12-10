import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/prepayment.dart';

void main() {
  test('the extra clears a 60 month loan inside a 36 month target', () {
    final extra = extraToFinishIn(100000, 12, 60, 36);
    expect(extra, greaterThan(0));
    final months = payoffWithExtra(100000, 12, 60, extra).rows.length;
    expect(months, lessThanOrEqualTo(36));
    expect(months, 36);
  });

  test('a cent less does not make the target', () {
    final extra = extraToFinishIn(100000, 12, 60, 36);
    final months = payoffWithExtra(100000, 12, 60, extra - 0.01).rows.length;
    expect(months, greaterThan(36));
  });

  test('the extra is more when the target is shorter', () {
    final thirty = extraToFinishIn(100000, 12, 60, 30);
    final forty = extraToFinishIn(100000, 12, 60, 40);
    expect(thirty, greaterThan(forty));
    expect(payoffWithExtra(100000, 12, 60, thirty).rows.length,
        lessThanOrEqualTo(30));
  });

  test('a target at or beyond the term needs no extra', () {
    expect(extraToFinishIn(100000, 12, 60, 60), 0);
    expect(extraToFinishIn(100000, 12, 60, 72), 0);
  });

  test('a zero rate loan needs the balance spread over the target', () {
    final extra = extraToFinishIn(12000, 0, 24, 12);
    // 12,000 over 12 months is 1,000 a month, 500 of it extra.
    expect(extra, closeTo(500, 0.01));
    expect(payoffWithExtra(12000, 0, 24, extra).rows.length,
        lessThanOrEqualTo(12));
  });

  test('a target below one month is refused', () {
    expect(() => extraToFinishIn(100000, 12, 60, 0), throwsArgumentError);
  });

  test('the extra is not more than the loan itself', () {
    final extra = extraToFinishIn(5000, 12, 60, 1);
    expect(extra, lessThanOrEqualTo(5000));
    expect(payoffWithExtra(5000, 12, 60, extra).rows.length, 1);
  });
}
