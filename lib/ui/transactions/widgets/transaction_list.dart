import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_components.dart';
import '../../widgets/app_format.dart';
import '../transaction_preview.dart';
import 'delete_confirmation.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({
    super.key,
    required this.entries,
    required this.onTransaction,
    this.onDelete,
  });

  final List<TransactionPreview> entries;
  final ValueChanged<TransactionPreview> onTransaction;
  final ValueChanged<TransactionPreview>? onDelete;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Panel(child: Text('No transactions to show.'));
    }
    final onDelete = this.onDelete;
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final inlineAmount =
              constraints.maxWidth >=
              72 +
                  MediaQuery.textScalerOf(context)
                      .scale(onDelete != null ? 270 : 225);
          return ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const Divider(
              height: 1,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
            ),
            itemBuilder: (context, index) {
              final entry = entries[index];

              return _TransactionRow(
                entry: entry,
                inlineAmount: inlineAmount,
                onTap: () => onTransaction(entry),
                onDelete: onDelete == null ? null : () => onDelete(entry),
              );
            },
          );
        },
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.entry,
    required this.inlineAmount,
    required this.onTap,
    required this.onDelete,
  });

  final TransactionPreview entry;
  final bool inlineAmount;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  Future<void> _selectAction(BuildContext context, String action) async {
    if (action == 'edit') {
      onTap();
    } else {
      final confirmed = await showDeleteConfirmation(context, entry.title);
      if (confirmed == true && context.mounted) onDelete?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context)
        .formatShortMonthDay(entry.date);
    final sign = entry.isIncome ? '+' : '−';
    final amount = Text(
      '$sign${formatMoney(entry.transaction.amount)}',
      style: text.titleSmall?.copyWith(color: entry.isIncome ? forest : ink),
    );
    final details = Text('$date · ${entry.group}');
    final menu = onDelete != null
        ? PopupMenuButton<String>(
            tooltip: 'Transaction actions',
            onSelected: (action) => _selectAction(context, action),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          )
        : null;
    return ListTile(
      leading: IconTile(entry.icon, background: entry.color, size: 40),
      title: Text(entry.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [details, if (!inlineAmount) amount],
      ),
      trailing: inlineAmount
          ? Row(mainAxisSize: MainAxisSize.min, children: [amount, ?menu])
          : menu,
      onTap: onTap,
    );
  }
}
