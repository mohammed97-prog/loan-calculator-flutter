import 'package:flutter/material.dart';

import 'loan.dart';

void main() => runApp(const LoanApp());

class LoanApp extends StatelessWidget {
  const LoanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan Calculator',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final amount = TextEditingController(text: '100000');
  final rate = TextEditingController(text: '12');
  final months = TextEditingController(text: '60');
  List<ScheduleRow> rows = [];
  String? error;

  void _calculate() {
    try {
      final result = amortization(double.parse(amount.text),
          double.parse(rate.text), int.parse(months.text));
      setState(() {
        rows = result;
        error = null;
      });
    } catch (_) {
      setState(() {
        rows = [];
        error = 'Check the values you entered';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loan Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount')),
            TextField(
                controller: rate,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Annual rate (%)')),
            TextField(
                controller: months,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Months')),
            const SizedBox(height: 12),
            FilledButton(onPressed: _calculate, child: const Text('Calculate')),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            if (rows.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Monthly payment: ${rows.first.payment.toStringAsFixed(2)}'),
              Expanded(
                child: ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (_, i) {
                    final r = rows[i];
                    return ListTile(
                      dense: true,
                      title: Text('Month ${r.month}'),
                      subtitle: Text(
                          'Interest ${r.interest.toStringAsFixed(2)}  Principal ${r.principal.toStringAsFixed(2)}'),
                      trailing: Text(r.balance.toStringAsFixed(2)),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
