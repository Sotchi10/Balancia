import 'package:flutter/material.dart';

import '../../data/app_settings.dart';
import '../../services/balancia_session.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/app_format.dart';

class IncomeSetupScreen extends StatelessWidget {
  const IncomeSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Brand(),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    children: [
                      _SetupIllustration(),
                      SizedBox(height: 24),
                      _IncomeForm(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SetupIllustration extends StatelessWidget {
  const _SetupIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 164,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lilac,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Image.asset('assets/income-illustration.png', fit: BoxFit.contain),
    );
  }
}

class _IncomeForm extends StatefulWidget {
  const _IncomeForm();

  @override
  State<_IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends State<_IncomeForm> {
  final incomeController = TextEditingController();

  String? errorMessage;

  @override
  void dispose() {
    incomeController.dispose();
    super.dispose();
  }

  void onContinue() {
    final income = double.tryParse(incomeController.text);

    if (income == null || !income.isFinite || income <= 0) {
      setState(() {
        errorMessage = 'Please enter a valid income';
      });
      return;
    }

    final session = BalanciaSession();
    try {
      session.setMonthlyIncome(DateTime.now(), income);
    } on Exception catch (error) {
      setState(() => errorMessage = validationMessage(error));
      return;
    }
    Navigator.pushReplacementNamed(context, '/overview', arguments: session);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Set your monthly income',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        const Text('Start by entering your monthly income.'),

        const SizedBox(height: 24),

        TextField(
          controller: incomeController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Monthly income ($appCurrency)',
            hintText: '0.00',
            prefixText: '\$ ',
            border: const OutlineInputBorder(),
            errorText: errorMessage,
          ),
          onChanged: (value) {
            setState(() {
              errorMessage = null;
            });
          },
        ),

        const SizedBox(height: 20),

        ElevatedButton(
          onPressed: onContinue,
          style: ElevatedButton.styleFrom(
            backgroundColor: lime,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.all(16),
          ),
          child: const Text(
            'Continue',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
