# loan-calculator-flutter

Fixed-rate loan calculator. Enter an amount, annual rate and term to get the
monthly payment and a month-by-month amortization schedule.

## Run

```
flutter pub get
flutter run
flutter test
```

## Details

- `lib/loan.dart` payment formula, schedule generation, total interest,
 the balance after a given month, the cost of credit as a percentage of the
 amount borrowed and a CSV export of the schedule
- `lib/prepayment.dart` schedule with a fixed extra monthly payment, and how
  many months and how much interest the extra payment saves
- `lib/main.dart` simple form and list UI
- `test/loan_test.dart` checks a known payment, the zero-rate case and that
  the schedule pays the loan down to zero
- `test/prepayment_test.dart` checks the extra-payment schedule and savings

Payment formula: `P * r / (1 - (1 + r)^-n)` with `r` as the monthly rate.
