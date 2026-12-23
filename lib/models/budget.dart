import 'category.dart';

enum BudgetRule { spendingSavings, needsWantsSavings }

class Budget {
  final int month;
  final int year;
  final BudgetRule rule;
  final double spendingPercent;
  final double needsPercent;
  final double wantsPercent;
  final double savingsPercent;
  final bool isCustom;

  Budget({
    required this.month,
    required this.year,
    this.rule = BudgetRule.needsWantsSavings,
    this.spendingPercent = 75,
    this.needsPercent = 50,
    this.wantsPercent = 30,
    double? savingsPercent,
    this.isCustom = false,
  }) : savingsPercent =
           savingsPercent ?? (rule == BudgetRule.spendingSavings ? 25 : 20);

  Map<BudgetType, double> get percentages => {
    if (rule == BudgetRule.spendingSavings)
      BudgetType.spending: spendingPercent
    else ...{
      BudgetType.needs: needsPercent,
      BudgetType.wants: wantsPercent,
    },
    BudgetType.savings: savingsPercent,
  };
}
