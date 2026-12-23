import '../models/budget.dart';
import '../models/transaction.dart';
import 'budget_service.dart';
import 'report_service.dart';
import 'transaction_service.dart';

class BalanciaSession {
  final transactions = TransactionService();
  late final budgets = BudgetService(transactions);
  late final reports = ReportService(transactions, budgets);

  Budget budgetFor(DateTime period) {
    if (!budgets.hasBudget(period.month, period.year)) {
      budgets.setBudget(Budget(month: period.month, year: period.year));
    }
    return budgets.getBudget(period.month, period.year);
  }

  Transaction? regularIncomeFor(DateTime period) {
    return transactions
        .getMonthlyTransactions(period.month, period.year)
        .where(
          (entry) =>
              entry.type == TransactionType.income &&
              entry.incomeSource == IncomeSource.regular,
        )
        .firstOrNull;
  }

  void setMonthlyIncome(DateTime date, double amount) {
    final existing = regularIncomeFor(date);
    saveTransaction(
      original: existing,
      description: existing?.description ?? 'Monthly income',
      amount: amount,
      date: existing?.date ?? date,
      type: TransactionType.income,
      incomeSource: IncomeSource.regular,
    );
  }

  void saveBudget(Budget budget, double monthlyIncome) {
    budgets.validateBudget(budget);
    final period = DateTime(budget.year, budget.month);
    if (monthlyIncome == 0) {
      final existing = regularIncomeFor(period);
      if (existing != null) transactions.deleteTransaction(existing.id);
    } else {
      setMonthlyIncome(period, monthlyIncome);
    }
    budgets.setBudget(budget);
  }

  void saveTransaction({
    Transaction? original,
    required String description,
    required double amount,
    required DateTime date,
    required TransactionType type,
    int? categoryId,
    IncomeSource incomeSource = IncomeSource.unexpected,
  }) {
    if (type == TransactionType.income &&
        incomeSource == IncomeSource.regular) {
      final existing = regularIncomeFor(date);
      if (existing != null && existing.id != original?.id) {
        throw Exception('Monthly income is already recorded for this month.');
      }
    }
    final transaction = Transaction(
      id: original?.id ?? transactions.nextTransactionId(),
      description: description.trim(),
      amount: amount,
      type: type,
      date: date,
      categoryId: type == TransactionType.expense ? categoryId : null,
      incomeSource: type == TransactionType.expense
          ? IncomeSource.regular
          : incomeSource,
    );
    if (original == null) {
      transactions.addTransaction(transaction);
    } else {
      transactions.editTransaction(transaction);
    }
  }
}
