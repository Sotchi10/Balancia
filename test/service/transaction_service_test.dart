import 'package:balancia/models/transaction.dart';
import 'package:balancia/services/transaction_service.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction expense(int id, double amount, int categoryId, DateTime date) {
  return Transaction(
    id: id,
    description: 'Expense',
    amount: amount,
    type: TransactionType.expense,
    categoryId: categoryId,
    date: date,
  );
}

void main() {
  group('TransactionService', () {
    test('adds regular and unexpected income and expenses', () {
      final service = TransactionService();
      service.addTransaction(
        Transaction(
          id: 1,
          description: 'Salary',
          amount: 1000,
          type: TransactionType.income,
          date: DateTime(2026, 1, 1),
        ),
      );
      service.addUnexpectedIncome(
        id: 2,
        description: 'Gift',
        amount: 50,
        date: DateTime(2026, 1, 3),
      );
      service.addTransaction(expense(3, 20, 1, DateTime(2026, 1, 4)));
      expect(service.getTotalIncome(1, 2026), 1050);
      expect(service.getUnexpectedIncome(1, 2026), 50);
      expect(service.getTotalExpenses(1, 2026), 20);
      expect(service.getTransactions(), hasLength(3));
    });

    test('rejects invalid IDs, amounts and descriptions', () {
      final service = TransactionService();
      expect(() {
        service.addTransaction(expense(0, 10, 1, DateTime(2026, 1, 1)));
      }, throwsException);
      expect(() {
        service.addTransaction(expense(1, 0, 1, DateTime(2026, 1, 1)));
      }, throwsException);
      expect(() {
        service.addTransaction(expense(1, -1, 1, DateTime(2026, 1, 1)));
      }, throwsException);
      expect(() {
        service.addTransaction(expense(1, 1.001, 1, DateTime(2026, 1, 1)));
      }, throwsException);
      expect(() {
        service.addTransaction(
          Transaction(
            id: 1,
            description: ' ',
            amount: 10,
            type: TransactionType.income,
            date: DateTime(2026, 1, 1),
          ),
        );
      }, throwsException);
    });

    test('rejects duplicate IDs and missing or invalid expense categories', () {
      final service = TransactionService();
      service.addTransaction(expense(1, 10, 1, DateTime(2026, 1, 1)));
      expect(() {
        service.addTransaction(expense(1, 20, 1, DateTime(2026, 1, 1)));
      }, throwsException);
      expect(() {
        service.addTransaction(
          Transaction(
            id: 2,
            description: 'Missing category',
            amount: 10,
            type: TransactionType.expense,
            date: DateTime(2026, 1, 1),
          ),
        );
      }, throwsException);
      expect(() {
        service.addTransaction(expense(2, 10, 99, DateTime(2026, 1, 1)));
      }, throwsException);
    });

    test('filters month and year and updates totals after edit and delete', () {
      final service = TransactionService();
      service.addTransaction(expense(1, 100, 1, DateTime(2026, 1, 1)));
      service.addTransaction(expense(2, 20, 1, DateTime(2026, 2, 1)));
      service.addTransaction(expense(3, 30, 1, DateTime(2027, 1, 1)));
      expect(service.getMonthlyTransactions(1, 2026), hasLength(1));
      service.editTransaction(expense(1, 150, 5, DateTime(2026, 2, 2)));
      expect(service.getTotalExpenses(1, 2026), 0);
      expect(service.getTotalExpenses(2, 2026), 170);
      expect(service.getMonthlyTransactions(2, 2026).first.categoryId, 5);
      expect(service.getMonthlyTransactions(2, 2026).last.categoryId, 1);
      service.deleteTransaction(1);
      expect(service.getTotalExpenses(2, 2026), 20);
      expect(service.getTotalExpenses(1, 2027), 30);
    });

    test('rejects edits and deletes for missing transactions', () {
      final service = TransactionService();
      expect(() {
        service.editTransaction(expense(1, 10, 1, DateTime(2026, 1, 1)));
      }, throwsException);
      expect(() {
        service.deleteTransaction(1);
      }, throwsException);
    });
  });
}
