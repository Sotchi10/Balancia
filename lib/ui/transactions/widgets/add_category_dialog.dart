import 'package:flutter/material.dart';

import '../../../models/category.dart';
import '../../../services/category_service.dart';
import '../../theme/app_theme.dart';

class AddCategoryDialog extends StatefulWidget {
  const AddCategoryDialog({super.key, required this.categoryService});

  final CategoryService categoryService;

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final _nameController = TextEditingController();
  BudgetType _budgetType = BudgetType.needs;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addCategory() {
    try {
      final category = widget.categoryService.createCategory(
        name: _nameController.text,
        budgetType: _budgetType,
      );
      Navigator.pop(context, category);
    } on ArgumentError catch (error) {
      setState(() => _nameError = error.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add category'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Category name',
                errorText: _nameError,
                errorMaxLines: 3,
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              onSubmitted: (_) => _addCategory(),
            ),
            DropdownButtonFormField<BudgetType>(
              initialValue: _budgetType,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Budget group'),
              items: const [
                DropdownMenuItem(value: BudgetType.needs, child: Text('Needs')),
                DropdownMenuItem(value: BudgetType.wants, child: Text('Wants')),
              ],
              onChanged: (value) {
                if (value != null) _budgetType = value;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _addCategory, child: const Text('Add')),
      ],
    );
  }
}
