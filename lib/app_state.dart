import 'package:flutter/material.dart';

/// The numbers typed on the screens, kept in one place so every tab works off
/// the same loan.
class LoanState extends ChangeNotifier {
  LoanState() {
    for (final controller in controllers) {
      controller.addListener(notifyListeners);
    }
  }

  final amount = TextEditingController(text: '100000');
  final rate = TextEditingController(text: '12');
  final months = TextEditingController(text: '60');

  final income = TextEditingController(text: '20000');
  final ratio = TextEditingController(text: '50');

  final extra = TextEditingController(text: '500');
  final target = TextEditingController(text: '36');

  final changeMonth = TextEditingController(text: '24');
  final newRate = TextEditingController(text: '14');

  final arrangement = TextEditingController(text: '1');
  final paidMonths = TextEditingController(text: '24');
  final feePercent = TextEditingController(text: '2');

  List<TextEditingController> get controllers => [
        arrangement,
        amount,
        rate,
        months,
        income,
        ratio,
        extra,
        target,
        changeMonth,
        newRate,
        paidMonths,
        feePercent,
      ];

  double get loanAmount => number(amount);
  double get annualRate => number(rate);
  int get term => number(months).round();
  double get monthlyIncome => number(income);
  double get maxRatio => number(ratio) / 100;
  double get extraPerMonth => number(extra);
  int get targetMonths => number(target).round();
  int get repriceMonth => number(changeMonth).round();
  double get repricedRate => number(newRate);
  int get paid => number(paidMonths).round();
  double get fee => number(feePercent);

  /// Arrangement fee on the amount borrowed, as a percentage.
  double get arrangementFeePercent => number(arrangement);

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

double number(TextEditingController controller) =>
    double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;
