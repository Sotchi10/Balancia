import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/app_settings.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../services/balancia_session.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/app_format.dart';
import '../widgets/app_layout.dart';
import '../widgets/form_actions.dart';
import 'transaction_preview.dart';
import 'widgets/add_category_dialog.dart';
import 'widgets/delete_confirmation.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({
    super.key,
    required this.session,
    required this.initialDate,
    this.transaction,
  });

  final BalanciaSession session;
  final DateTime initialDate;
  final Transaction? transaction;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  late final _categoryService = widget.session.transactions.categories;
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late bool _isIncome;
  late DateTime _date;
  int? _categoryId;
  String? _error;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _isIncome = transaction?.type == TransactionType.income;
    _date = transaction?.date ?? widget.initialDate;
    _categoryId = transaction?.categoryId;
    _amount = TextEditingController(
      text: transaction?.amount.toStringAsFixed(2),
    );
    _description = TextEditingController(text: transaction?.description);
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null) {
      setState(() => _error = 'Enter a valid amount.');
      return;
    }
    final original = widget.transaction;
    try {
      widget.session.saveTransaction(
        original: original,
        description: _description.text,
        amount: amount,
        date: _date,
        type: _isIncome ? TransactionType.income : TransactionType.expense,
        categoryId: _categoryId,
        incomeSource: original?.type == TransactionType.income
            ? original!.incomeSource
            : IncomeSource.unexpected,
      );
    } on Exception catch (error) {
      setState(() => _error = validationMessage(error));
      return;
    }
    Navigator.pop(context, _date);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (date != null && mounted) {
      setState(() => _date = date);
    }
  }

  Future<void> _confirmDelete(Transaction transaction) async {
    final confirmed = await showDeleteConfirmation(
      context,
      transaction.description,
    );
    if (confirmed == true && mounted) {
      widget.session.transactions.deleteTransaction(transaction.id);
      Navigator.pop(context);
    }
  }

  void _selectType(Set<bool> selection) {
    setState(() {
      _isIncome = selection.single;
    });
  }

  Future<void> _addCategory() async {
    FocusScope.of(context).unfocus();
    final category = await showDialog<Category>(
      context: context,
      builder: (_) => AddCategoryDialog(categoryService: _categoryService),
    );
    if (category == null || !mounted) return;
    setState(() => _categoryId = category.id);
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final isEditing = transaction != null;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final titleStyle = theme.appBarTheme.titleTextStyle!;
    final titleLineHeight =
        MediaQuery.textScalerOf(context).scale(titleStyle.fontSize!) *
        titleStyle.height!;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: math.max(
          theme.appBarTheme.toolbarHeight!,
          titleLineHeight * 2 + AppSpacing.xs,
        ),
        title: Text(
          isEditing ? 'Edit transaction' : 'Add transaction',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: const CloseButton(),
        actions: [
          if (transaction != null)
            IconButton(
              tooltip: 'Delete transaction',
              onPressed: () => _confirmDelete(transaction),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: PageBody(
        width: 600,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              style: SegmentedButton.styleFrom(
                backgroundColor: Colors.white,
                selectedBackgroundColor: lime,
                selectedForegroundColor: ink,
                textStyle: text.labelLarge,
                minimumSize: const Size(0, 52),
              ),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Expense')),
                ButtonSegment(value: true, label: Text('Income')),
              ],
              selected: {_isIncome},
              onSelectionChanged: _selectType,
            ),
            const SizedBox(height: AppSpacing.lg),
            _TransactionDetails(amount: _amount, description: _description),
            if (!_isIncome) ...[
              const SizedBox(height: AppSpacing.lg),
              _TransactionCategories(
                categories: _categoryService.getCategories(),
                selectedCategoryId: _categoryId,
                onChanged: (id) => setState(() => _categoryId = id),
                onAdd: _addCategory,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            _TransactionDate(date: _date, onTap: _pickDate),
            const SizedBox(height: AppSpacing.xl),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  error,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            FormActions(
              saveLabel: isEditing ? 'Save changes' : 'Save transaction',
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionDetails extends StatelessWidget {
  const _TransactionDetails({required this.amount, required this.description});

  final TextEditingController amount;
  final TextEditingController description;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Details', style: text.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            style: text.titleLarge,
            decoration: const InputDecoration(
              labelText: 'Amount in $appCurrency',
              hintText: '0.00',
              prefixText: r'$ ',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: description,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'e.g. Weekly groceries',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCategories extends StatelessWidget {
  const _TransactionCategories({
    required this.categories,
    required this.selectedCategoryId,
    required this.onChanged,
    required this.onAdd,
  });

  final List<Category> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Category', style: text.titleLarge),
                TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add category'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final category in categories)
                ChoiceChip(
                  label: Text(category.name),
                  avatar: Icon(
                    expenseCategoryIcons[category.name] ?? Icons.label_outline,
                    size: 17,
                    color: ink,
                  ),
                  selected: selectedCategoryId == category.id,
                  onSelected: (selected) =>
                      onChanged(selected ? category.id : null),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransactionDate extends StatelessWidget {
  const _TransactionDate({required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = MaterialLocalizations.of(context).formatMediumDate(date);

    return Panel(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: const IconTile(
          Icons.calendar_today_outlined,
          background: lilac,
        ),
        title: const Text('Date'),
        subtitle: Text(label),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
