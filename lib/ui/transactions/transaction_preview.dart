import 'package:flutter/material.dart';

import '../../models/budget.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../theme/app_theme.dart';

const expenseCategoryIcons = {
  'Food': Icons.shopping_basket_outlined,
  'Rent': Icons.home_outlined,
  'Transportation': Icons.train_outlined,
  'Shopping': Icons.shopping_bag_outlined,
  'Entertainment': Icons.local_activity_outlined,
  'Healthcare': Icons.medical_services_outlined,
  'Education': Icons.school_outlined,
};

class TransactionPreview {
  const TransactionPreview(this.transaction, this.category, this.rule);

  final Transaction transaction;
  final Category? category;
  final BudgetRule rule;

  String get title => transaction.description;
  DateTime get date => transaction.date;
  bool get isIncome => transaction.type == TransactionType.income;

  String get group {
    if (isIncome) return 'Income';
    if (rule == BudgetRule.spendingSavings) return 'Spending';
    return category?.budgetType == BudgetType.wants ? 'Wants' : 'Needs';
  }

  IconData get icon => isIncome
      ? Icons.account_balance_wallet_outlined
      : expenseCategoryIcons[category?.name] ?? Icons.label_outline;

  Color get color => isIncome
      ? lime
      : category?.budgetType == BudgetType.wants
      ? peach
      : mint;
}
