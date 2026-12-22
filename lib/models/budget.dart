enum BudgetRule { spendingSavings, needsWantsSavings }

class Budget {
  final int month;
  final int year;
  final BudgetRule rule;
  final double spendingPercent;
  final double needsPercent;
  final double wantsPercent;
  final double savingsPercent;

  Budget({
    required this.month,
    required this.year,
    this.rule = BudgetRule.needsWantsSavings,
    this.spendingPercent = 75,
    this.needsPercent = 50,
    this.wantsPercent = 30,
    double? savingsPercent,
  }) : savingsPercent =
           savingsPercent ?? (rule == BudgetRule.spendingSavings ? 25 : 20);
}
