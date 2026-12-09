import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/loan.dart';
import 'package:loan_calculator/statement.dart';

void main() {
  test('a 60 month loan gives five years of twelve instalments', () {
    final years = annualSummary(amortization(100000, 12, 60));
    expect(years.length, 5);
    expect(years.map((year) => year.months), [12, 12, 12, 12, 12]);
    expect(years.map((year) => year.year), [1, 2, 3, 4, 5]);
  });

  test('the last year holds the instalments the term has left', () {
    final years = annualSummary(amortization(100000, 12, 30));
    expect(years.map((year) => year.months), [12, 12, 6]);
    expect(years.last.year, 3);
  });

  test('year interest adds up to the interest of the whole schedule', () {
    final rows = amortization(100000, 12, 60);
    final years = annualSummary(rows);
    final sum = years.fold(0.0, (total, year) => total + year.interest);
    // Each year is rounded to cents, so the sum can drift by a cent or two.
    expect(sum, closeTo(totalInterest(rows), 0.03));
    expect(sum, closeTo(33466.69, 0.03));
  });

  test('each year splits its payments into interest and principal', () {
    for (final year in annualSummary(amortization(75000, 10.5, 48))) {
      expect(year.interest + year.principal, closeTo(year.payments, 0.02));
    }
  });

  test('the closing balance falls every year and ends at zero', () {
    final years = annualSummary(amortization(100000, 12, 60));
    for (var i = 1; i < years.length; i++) {
      expect(years[i].closingBalance, lessThan(years[i - 1].closingBalance));
    }
    expect(years.last.closingBalance, 0);
    // 12% over 60 months on 100000: 84,470.98 is still owed after year one.
    expect(years.first.closingBalance, closeTo(84470.98, 0.01));
  });

  test('the first year carries the most interest', () {
    final years = annualSummary(amortization(100000, 12, 60));
    for (var i = 1; i < years.length; i++) {
      expect(years[i].interest, lessThan(years[i - 1].interest));
    }
  });

  test('a zero rate loan has no interest in any year', () {
    final years = annualSummary(amortization(1200, 0, 12));
    expect(years.length, 1);
    expect(years.single.interest, 0);
    expect(years.single.payments, 1200);
    expect(years.single.closingBalance, 0);
  });

  test('an empty schedule gives no years', () {
    expect(annualSummary(const []), isEmpty);
  });
}
