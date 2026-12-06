# loan-calculator-flutter

Fixed-rate loan calculator. Enter an amount, annual rate and term to get the
monthly payment and a month-by-month amortization schedule.

## Run

```
flutter pub get
flutter run
flutter test
```

Flutter is not installed on the machine this was built on, so the UI has not
been run. The calculation logic is covered by the unit tests, and
`dart run example/main.dart` prints a payment, a settlement figure and an
affordability check.

## Details

- `lib/loan.dart` payment formula, schedule generation, total interest,
 the balance after a given month, the cost of credit as a percentage of the
 amount borrowed and a CSV export of the schedule
- `lib/prepayment.dart` schedule with a fixed extra monthly payment, and how
  many months and how much interest the extra payment saves
- `lib/affordability.dart` the debt burden ratio (payment over monthly income),
  the largest loan that keeps the payment inside a share of income, and a check
  of a requested amount against that ceiling
- `lib/settlement.dart` settlement figure for paying the loan off early: the
  outstanding principal after the instalments already paid, an early
  settlement fee as a percentage of it, the amount due to close the loan and
  the interest on the instalments that will not be paid
- `lib/repricing.dart` schedule after a rate change: the instalments already
  paid stay as they were, the balance left is spread over the months that
  remain at the new rate, and the extra interest over the original rate is
  reported
- `lib/main.dart` simple form and list UI
- `test/loan_test.dart` checks a known payment, the zero-rate case and that
  the schedule pays the loan down to zero
- `test/prepayment_test.dart` checks the extra-payment schedule and savings
- `test/settlement_test.dart` checks the settlement figure against the
  schedule, the fee and the interest saved
- `test/repricing_test.dart` checks the repriced schedule, the change in the
  instalment and the extra interest

Payment formula: `P * r / (1 - (1 + r)^-n)` with `r` as the monthly rate.
