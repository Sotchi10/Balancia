import 'package:flutter/material.dart';

import '../../data/app_settings.dart';
import '../../models/category.dart';
import '../budget/budget_preview.dart';
import '../theme/app_theme.dart';
import '../transactions/transaction_preview.dart';
import '../transactions/widgets/transaction_list.dart';
import '../widgets/app_components.dart';
import '../widgets/app_format.dart';
import '../widgets/app_layout.dart';
import '../widgets/balance_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.period,
    required this.balance,
    required this.income,
    required this.expenses,
    required this.recentTransactions,
    required this.budgetComparison,
    required this.onTransactions,
    required this.onBudget,
    required this.onSettings,
    required this.onTransaction,
  });

  final String period;
  final double balance;
  final double income;
  final double expenses;
  final List<TransactionPreview> recentTransactions;
  final Map<BudgetType, Map<String, double>> budgetComparison;
  final VoidCallback onTransactions;
  final VoidCallback onBudget;
  final VoidCallback onSettings;
  final ValueChanged<TransactionPreview> onTransaction;

  @override
  Widget build(BuildContext context) {
    return PageBody(
      onSettings: onSettings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader('Overview', period: period),
          const SizedBox(height: AppSpacing.xl),
          TwoColumnLayout(
            leading: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BalanceCard(
                  currency: appCurrency,
                  available: formatMoney(balance),
                  income: formatMoney(income),
                  expenses: formatMoney(expenses),
                ),
                const SizedBox(height: AppSpacing.xl),
                _BudgetOverview(
                  comparison: budgetComparison,
                  onBudget: onBudget,
                ),
              ],
            ),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: 'Recent transactions',
                  action: 'See all',
                  onAction: onTransactions,
                ),
                TransactionList(
                  entries: recentTransactions,
                  onTransaction: onTransaction,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetOverview extends StatelessWidget {
  const _BudgetOverview({required this.comparison, required this.onBudget});

  final Map<BudgetType, Map<String, double>> comparison;
  final VoidCallback onBudget;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Budget overview',
            action: 'View budget',
            onAction: onBudget,
          ),
          const SizedBox(height: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xl,
            children: [
              for (final entry in comparison.entries)
                _BudgetProgress(
                  type: entry.key,
                  actual: entry.value['actual']!,
                  allocated: entry.value['allocated']!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetProgress extends StatelessWidget {
  const _BudgetProgress({
    required this.type,
    required this.actual,
    required this.allocated,
  });

  final BudgetType type;
  final double actual;
  final double allocated;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final group = budgetAllocation(type, 0, allocated);
    final isSavings = type == BudgetType.savings;
    final progress = allocated > 0 ? (actual / allocated).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Text(group.name, style: text.titleSmall),
            if (isSavings)
              Text('${group.amount} reserved', style: text.bodySmall)
            else
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: formatMoney(actual),
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: ' / ${group.amount}'),
                  ],
                ),
                style: text.bodySmall,
              ),
          ],
        ),
        if (!isSavings)
          LinearProgressIndicator(
            value: progress,
            color: group.color,
            backgroundColor: line,
            minHeight: AppSpacing.xs,
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            semanticsLabel: '${group.name} budget progress',
          ),
      ],
    );
  }
}
