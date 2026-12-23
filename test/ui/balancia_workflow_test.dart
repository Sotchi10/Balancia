import 'package:balancia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Available spending follows the saved budget and recorded transactions',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const BalanciaApp());

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> tapText(String text) => tap(find.text(text));
      Future<void> tab(String name) => tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(name),
        ),
      );

      Finder field(String label) => find.widgetWithText(TextFormField, label);
      await tester.enterText(find.byType(TextField), '250');
      await tapText('Continue');
      expect(find.text('Monthly income'), findsOneWidget);
      expect(find.text(r'$200.00'), findsOneWidget);
      expect(find.text(r'$50.00 reserved'), findsOneWidget);

      await tab('Transactions');
      expect(find.text('Available to spend'), findsOneWidget);
      expect(find.text(r'$200.00'), findsOneWidget);
      await tapText('Add transaction');
      await tester.enterText(field('Amount in USD'), '80');
      await tester.enterText(field('Description'), 'Groceries');
      await tapText('Save transaction');
      expect(find.text('Expense category is required.'), findsOneWidget);
      await tapText('Food');
      await tapText('Save transaction');
      expect(find.text(r'$120.00'), findsOneWidget);

      await tapText('Groceries');
      expect(find.text('80.00'), findsOneWidget);
      await tester.enterText(field('Amount in USD'), '100');
      await tapText('Save changes');
      expect(find.text(r'$100.00'), findsOneWidget);

      await tapText('Add transaction');
      await tapText('Income');
      await tester.enterText(field('Amount in USD'), '50');
      await tester.enterText(field('Description'), 'Bonus');
      await tapText('Save transaction');
      expect(find.text(r'$140.00'), findsOneWidget);

      await tab('Budget');
      final monthlyIncome = field('Monthly income in USD');
      expect(find.text('250.00'), findsOneWidget);
      await tester.enterText(monthlyIncome, '1200');
      await tapText('Custom Rule');
      await tester.enterText(field('Spending'), '60');
      await tester.enterText(field('Savings'), '40');
      await tapText('Apply');
      expect(find.text(r'$750.00'), findsOneWidget);
      expect(find.text(r'$500.00'), findsOneWidget);
      await tapText('Save budget');
      await tab('Settings');
      expect(find.text('Savings goals'), findsNothing);

      await tab('Home');
      expect(find.text(r'$650.00'), findsOneWidget);
      expect(find.text(r'$500.00 reserved'), findsOneWidget);
      await tab('Transactions');
      expect(find.text(r'$650.00'), findsOneWidget);
      await tap(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Groceries'),
          matching: find.byTooltip('Transaction actions'),
        ),
      );
      await tapText('Delete');
      await tapText('Delete');
      expect(find.text('Groceries'), findsNothing);
      expect(find.text(r'$750.00'), findsOneWidget);
      await tab('Home');
      expect(find.text(r'$750.00'), findsOneWidget);

      await tab('Transactions');
      await tap(find.byTooltip('Choose reporting month'));
      await tap(find.byTooltip('Previous month'));
      await tapText('1');
      await tapText('OK');
      expect(find.text('No transactions to show.'), findsOneWidget);
      expect(find.text(r'$0.00'), findsOneWidget);
    },
  );
}
