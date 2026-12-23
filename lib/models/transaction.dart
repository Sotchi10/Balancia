enum TransactionType { income, expense }

enum IncomeSource { regular, unexpected }

class Transaction {
  final int id;
  final String description;
  final double amount;
  final TransactionType type;
  final int? categoryId;
  final DateTime date;
  final IncomeSource incomeSource;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    this.categoryId,
    required this.date,
    this.incomeSource = IncomeSource.regular,
  });
}
