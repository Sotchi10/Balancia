import 'package:balancia/models/category.dart';
import 'package:balancia/ui/navigation/overview_screen.dart';
import 'package:balancia/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Adds and selects an expense category across form visits', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: balanciaTheme(), home: const OverviewScreen()),
    );

    Future<void> tap(String label) async {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tap('Transactions');
    await tap('Add transaction');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Tomatoes',
    );
    await tap('Add category');

    final nameField = find.widgetWithText(TextField, 'Category name');
    await tap('Add');
    expect(find.text('Enter a category name.'), findsOneWidget);
    await tester.enterText(nameField, ' FOOD ');
    await tap('Add');
    expect(
      find.text('A category with that name already exists.'),
      findsOneWidget,
    );

    await tester.enterText(nameField, '  Gardening  ');
    await tester.tap(find.byType(DropdownButtonFormField<BudgetType>));
    await tester.pumpAndSettle();
    await tap('Wants');
    await tap('Add');

    final gardening = find.widgetWithText(ChoiceChip, 'Gardening');
    expect(tester.widget<ChoiceChip>(gardening).selected, isTrue);
    expect(find.text('Tomatoes'), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tap('Add transaction');
    expect(gardening, findsOneWidget);
    expect(tester.widget<ChoiceChip>(gardening).selected, isFalse);
    await tap('Income');
    expect(gardening, findsNothing);
    expect(find.text('Add category'), findsNothing);
  });
}
