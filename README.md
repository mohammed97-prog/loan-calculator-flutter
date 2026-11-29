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

- `lib/loan.dart` payment formula and schedule generation
- `lib/main.dart` simple form and list UI
- `test/loan_test.dart` checks a known payment, the zero-rate case and that
  the schedule pays the loan down to zero

Payment formula: `P * r / (1 - (1 + r)^-n)` with `r` as the monthly rate.
