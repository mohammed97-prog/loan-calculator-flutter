import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/loan.dart';

void main() {
  test('the fee comes out of what the customer receives', () {
    final fee = arrangementFee(100000, 12, 60, 1);
    expect(fee.fee, 1000);
    expect(fee.netProceeds, 99000);
    expect(fee.totalRepaid, closeTo(100000 + totalInterest(
        amortization(100000, 12, 60)), 0.01));
  });

  test('the cost of credit is measured against the money received', () {
    final fee = arrangementFee(100000, 12, 60, 2);
    final interest = totalInterest(amortization(100000, 12, 60));
    expect(fee.costOfCreditPercent,
        closeTo((interest + 2000) / 98000 * 100, 0.01));
    expect(fee.costOfCreditPercent, greaterThan(
        costOfCreditPercent(100000, amortization(100000, 12, 60))));
  });

  test('a zero fee leaves the loan as it was', () {
    final fee = arrangementFee(50000, 10, 24, 0);
    expect(fee.fee, 0);
    expect(fee.netProceeds, 50000);
    expect(fee.costOfCreditPercent,
        closeTo(costOfCreditPercent(50000, amortization(50000, 10, 24)), 0.01));
  });

  test('an impossible fee is refused', () {
    expect(() => arrangementFee(1000, 12, 12, -1), throwsArgumentError);
    expect(() => arrangementFee(1000, 12, 12, 100), throwsArgumentError);
    expect(() => arrangementFee(0, 12, 12, 1), throwsArgumentError);
  });
}
