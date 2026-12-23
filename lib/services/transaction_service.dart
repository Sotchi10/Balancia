import '../models/transaction.dart';
import 'category_service.dart';

class TransactionService {
  final List<Transaction> _transactions = [];
  final CategoryService categories;

  TransactionService([CategoryService? categoryService])
    : categories = categoryService ?? CategoryService();

  void addTransaction(Transaction transaction) {
    _validateTransaction(transaction);

    for (final item in _transactions) {
      if (item.id == transaction.id) {
        throw Exception('A transaction with this ID already existed.');
      }
    }
    _transactions.add(transaction);
  }

  Transaction addUnexpectedIncome({
    required int id,
    required String description,
    required double amount,
    required DateTime date,
    int? categoryId,
  }) {
    final transaction = Transaction(
      id: id,
      description: description,
      amount: amount,
      type: TransactionType.income,
      categoryId: categoryId,
      date: date,
      incomeSource: IncomeSource.unexpected,
    );
    addTransaction(transaction);
    return transaction;
  }

  double getUnexpectedIncome(int month, int year) {
    double total = 0;
    for (final transaction in _transactions) {
      if (transaction.type == TransactionType.income &&
          transaction.incomeSource == IncomeSource.unexpected &&
          transaction.date.month == month &&
          transaction.date.year == year) {
        total += transaction.amount;
      }
    }
    return total;
  }

  List<Transaction> getMonthlyTransactions(int month, int year) {
    _validatePeriod(month, year);
    final monthly = <Transaction>[];
    for (final transaction in _transactions) {
      if (transaction.date.month == month && transaction.date.year == year) {
        monthly.add(transaction);
      }
    }
    return monthly;
  }

  double getTotalIncome(int month, int year) {
    return _getTotal(month, year, TransactionType.income);
  }

  double getTotalExpenses(int month, int year) {
    return _getTotal(month, year, TransactionType.expense);
  }

  double _getTotal(int month, int year, TransactionType type) {
    double total = 0;
    for (final transaction in getMonthlyTransactions(month, year)) {
      if (transaction.type == type) {
        total += transaction.amount;
      }
    }
    return (total * 100).round() / 100;
  }

  void editTransaction(Transaction transaction) {
    _validateTransaction(transaction);

    for (int index = 0; index < _transactions.length; index++) {
      if (_transactions[index].id == transaction.id) {
        _transactions[index] = transaction;
        return;
      }
    }
    throw Exception('Transaction not found.');
  }

  void deleteTransaction(int id) {
    for (int index = 0; index < _transactions.length; index++) {
      if (_transactions[index].id == id) {
        _transactions.removeAt(index);
        return;
      }
    }

    throw Exception('Transaction not found.');
  }

  List<Transaction> getTransactions() {
    return List<Transaction>.from(_transactions);
  }

  int nextTransactionId() {
    final ids = _transactions.map((transaction) => transaction.id).toSet();
    var id = _transactions.length + 1;
    while (ids.contains(id)) {
      id++;
    }
    return id;
  }

  void _validateTransaction(Transaction transaction) {
    if (transaction.id <= 0) {
      throw Exception('Transaction ID must be positive.');
    }
    if (transaction.description.trim().isEmpty) {
      throw Exception('Description is required.');
    }
    if (!transaction.amount.isFinite || transaction.amount <= 0) {
      throw Exception('Amount must be greater than zero.');
    }
    final cents = transaction.amount * 100;
    if (cents > 9007199254740991) {
      throw Exception('Amount is too large.');
    }
    if ((cents - cents.round()).abs() > 0.000001) {
      throw Exception('Amount must have at most two decimal places.');
    }
    if (transaction.type == TransactionType.expense) {
      if (transaction.categoryId == null) {
        throw Exception('Expense category is required.');
      }
      categories.getCategory(transaction.categoryId!);
      if (transaction.incomeSource != IncomeSource.regular) {
        throw Exception('Expense cannot have an income source.');
      }
    } else if (transaction.categoryId != null) {
      throw Exception('Income cannot have a spending category.');
    }
  }

  void _validatePeriod(int month, int year) {
    if (month < 1 || month > 12 || year < 1) {
      throw Exception('Invalid month or year.');
    }
  }
}
