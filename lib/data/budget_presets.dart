import '../models/budget.dart';
import '../models/category.dart';
import '../ui/budget/budget_preview.dart';

const budgetMethods = <BudgetMethod>[
  (
    label: '50 / 30 / 20',
    description: 'Needs · Wants · Savings',
    rule: BudgetRule.needsWantsSavings,
    percentages: {
      BudgetType.needs: 50,
      BudgetType.wants: 30,
      BudgetType.savings: 20,
    },
  ),
  (
    label: '80 / 20',
    description: 'Spending · Savings',
    rule: BudgetRule.spendingSavings,
    percentages: {BudgetType.spending: 80, BudgetType.savings: 20},
  ),
];
