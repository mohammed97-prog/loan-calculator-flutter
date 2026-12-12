# loan-calculator-flutter

Fixed-rate loan calculator. Enter an amount, annual rate and term to get the
monthly payment and a month-by-month amortization schedule.

## Status

The app runs: the four tabs below were built and opened in a browser from this
source, with the loan, affordability, extra payment and settlement figures
worked out from the values on screen. The calculation logic is covered by the
unit tests, and `dart run example/main.dart` prints a payment, a settlement
figure and an affordability check.

## Run the app

The app code lives in `lib/`; the repository keeps no generated platform
folders. Create a runner for your platform once, then run:

```
flutter pub get
flutter create --platforms=web .
flutter run -d chrome
```

## The app

- **Loan** takes the amount, the annual rate and the term, and shows the
  monthly payment, the total interest and the cost of credit as a percentage of
  the amount borrowed, then the arrangement fee: a fee taken out of the money
  up front, so the customer receives less than they repay and the cost of
  credit is measured against what they actually receive. Below that is a year
  by year summary of the statement (what each
  loan year costs in interest and principal and the balance left at the end of
  it), the month by month schedule with a running balance and a CSV export of
  it.
- **Afford** takes the monthly income and the largest share of it the lender
  allows, then shows the payment as a share of income, whether it fits, and the
  largest loan and largest payment that income supports. It also prices the
  same loan three points higher, which is the check a lender runs before
  agreeing a rate: the payment then, its share of income, and the largest loan
  the income would still support at that rate.
- **Extra** adds a fixed amount to every instalment and shows how many months
  that takes off the term and how much interest it saves against the agreed
  term. It also works the other way: give it a target term and it says how much
  extra a month clears the loan inside that term, rounded up to the cent so the
  target is met.
- **Close** covers the two things the bank does to a running loan: a rate
  change in a chosen month, which shows the payment before and after and the
  extra interest over the original rate, and an early settlement figure with
  the outstanding principal, the fee and the interest no longer paid.

Every figure updates as the numbers are typed, and a value the calculation
cannot use shows its reason in place of the figures.

## Details

- `lib/loan.dart` payment formula, schedule generation, total interest,
 the balance after a given month, the cost of credit as a percentage of the
 amount borrowed and a CSV export of the schedule
- `lib/prepayment.dart` schedule with a fixed extra monthly payment, how many
  months and how much interest the extra payment saves, and `extraToFinishIn`,
  the extra a month needed to clear the loan within a target term
- `lib/affordability.dart` the debt burden ratio (payment over monthly income),
  the largest loan that keeps the payment inside a share of income, and a check
  of a requested amount against that ceiling
- `lib/settlement.dart` settlement figure for paying the loan off early: the
  outstanding principal after the instalments already paid, an early
  settlement fee as a percentage of it, the amount due to close the loan and
  the interest on the instalments that will not be paid
- `lib/statement.dart` the schedule grouped into loan years of twelve
  instalments, each with the amount paid, the interest and principal in it and
  the closing balance, for the annual statement
- `lib/repricing.dart` schedule after a rate change: the instalments already
  paid stay as they were, the balance left is spread over the months that
  remain at the new rate, and the extra interest over the original rate is
  reported
- `lib/main.dart` the shell with the four tabs
- `test/loan_test.dart` checks a known payment, the zero-rate case and that
  the schedule pays the loan down to zero
- `test/prepayment_test.dart` checks the extra-payment schedule and savings
- `test/settlement_test.dart` checks the settlement figure against the
  schedule, the fee and the interest saved
- `test/repricing_test.dart` checks the repriced schedule, the change in the
  instalment and the extra interest
- `test/target_term_test.dart` checks the extra for a target term: it meets
  the target, a cent less misses it, a shorter target costs more, a target at
  or beyond the term needs nothing, the zero rate case and a one month target
- `test/statement_test.dart` checks the year grouping, that the year interest
  adds up to the interest of the whole schedule and that the closing balance
  ends at zero

Payment formula: `P * r / (1 - (1 + r)^-n)` with `r` as the monthly rate.
