import 'package:flutter/material.dart';

import '../../models/budget.dart';
import '../../models/category.dart';
import '../theme/app_theme.dart';
import '../widgets/app_format.dart';

typedef BudgetAllocation = ({
  BudgetType type,
  String name,
  double percent,
  Color color,
  String amount,
});

typedef BudgetMethod = ({
  String label,
  String description,
  BudgetRule rule,
  Map<BudgetType, double> percentages,
});

BudgetAllocation budgetAllocation(
  BudgetType type,
  double percent,
  double? amount,
) {
  final (name, color) = switch (type) {
    BudgetType.spending => ('Spending', needsColor),
    BudgetType.needs => ('Needs', needsColor),
    BudgetType.wants => ('Wants', wantsColor),
    BudgetType.savings => ('Savings', savingsColor),
  };
  return (
    type: type,
    name: name,
    percent: percent,
    color: color,
    amount: amount == null ? '—' : formatMoney(amount),
  );
}
