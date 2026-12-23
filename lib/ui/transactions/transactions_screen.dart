import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/app_format.dart';
import '../widgets/app_layout.dart';
import 'transaction_preview.dart';
import 'widgets/transaction_list.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.entries,
    required this.balance,
    required this.period,
    required this.onPeriodTap,
    required this.onAdd,
    required this.onTransaction,
    required this.onDelete,
    this.onSettings,
  });

  final List<TransactionPreview> entries;
  final double balance;
  final String period;
  final VoidCallback onPeriodTap;
  final VoidCallback onAdd;
  final ValueChanged<TransactionPreview> onTransaction;
  final ValueChanged<TransactionPreview> onDelete;
  final VoidCallback? onSettings;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

enum _Filter {
  all('All'),
  expenses('Expenses'),
  income('Income');

  const _Filter(this.label);

  final String label;
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _Filter _filter = _Filter.all;

  void _selectFilter(_Filter filter) {
    setState(() {
      _filter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = switch (_filter) {
      _Filter.all => widget.entries,
      _Filter.expenses =>
        widget.entries.where((entry) => !entry.isIncome).toList(),
      _Filter.income =>
        widget.entries.where((entry) => entry.isIncome).toList(),
    };

    return PageBody(
      onSettings: widget.onSettings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            'Transactions',
            period: widget.period,
            onPeriodTap: widget.onPeriodTap,
          ),
          const SizedBox(height: AppSpacing.xl),
          TwoColumnLayout(
            leading: _TransactionSummary(
              balance: widget.balance,
              onAdd: widget.onAdd,
            ),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TransactionFilters(
                  selected: _filter,
                  onChanged: _selectFilter,
                ),
                const SizedBox(height: AppSpacing.md),
                TransactionList(
                  entries: entries,
                  onTransaction: widget.onTransaction,
                  onDelete: widget.onDelete,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionSummary extends StatelessWidget {
  const _TransactionSummary({required this.balance, required this.onAdd});

  final double balance;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TransactionBalance(balance: balance),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: lime,
            foregroundColor: ink,
          ),
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add transaction'),
        ),
      ],
    );
  }
}

class _TransactionFilters extends StatelessWidget {
  const _TransactionFilters({required this.selected, required this.onChanged});

  final _Filter selected;
  final ValueChanged<_Filter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final filter in _Filter.values)
          ChoiceChip(
            label: Text(filter.label),
            selected: selected == filter,
            onSelected: (_) => onChanged(filter),
          ),
      ],
    );
  }
}

class _TransactionBalance extends StatelessWidget {
  const _TransactionBalance({required this.balance});

  final double balance;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Row(
        children: [
          const IconTile(
            Icons.account_balance_wallet_outlined,
            background: mint,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Available to spend'),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatMoney(balance),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
