import 'package:flutter/material.dart';

import '../../data/budget_presets.dart';
import '../../models/category.dart';
import '../theme/app_theme.dart';
import '../widgets/app_format.dart';
import 'budget_preview.dart';

class CustomRuleDialog extends StatefulWidget {
  const CustomRuleDialog({super.key, this.appliedGroups});

  final List<BudgetAllocation>? appliedGroups;

  @override
  State<CustomRuleDialog> createState() => _CustomRuleDialogState();
}

class _CustomRuleDialogState extends State<CustomRuleDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<List<_AllocationDraft>> _ruleDrafts;
  late int _selectedTab;
  bool _showTotalError = false;

  @override
  void initState() {
    super.initState();
    final applied = widget.appliedGroups;
    final twoGroups = applied != null && applied.length == 2
        ? applied
        : [
            budgetAllocation(BudgetType.spending, 75, null),
            budgetAllocation(BudgetType.savings, 25, null),
          ];
    final threeGroups = applied != null && applied.length == 3
        ? applied
        : [
            for (final entry in budgetMethods.first.percentages.entries)
              budgetAllocation(entry.key, entry.value, null),
          ];

    _selectedTab = applied?.length == 3 ? 1 : 0;
    _ruleDrafts = [
      [for (final group in twoGroups) _AllocationDraft(group)],
      [for (final group in threeGroups) _AllocationDraft(group)],
    ];
  }

  @override
  void dispose() {
    for (final drafts in _ruleDrafts) {
      for (final draft in drafts) {
        draft.controller.dispose();
      }
    }
    super.dispose();
  }

  void _apply() {
    if (!_formKey.currentState!.validate()) return;

    final allocations = [
      for (final draft in _ruleDrafts[_selectedTab]) draft.toAllocation(),
    ];
    final total = allocations.fold(0.0, (sum, group) => sum + group.percent);
    if (total != 100) {
      setState(() => _showTotalError = true);
      return;
    }

    Navigator.pop(context, allocations);
  }

  void _selectTab(int index) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedTab = index;
      _showTotalError = false;
    });
  }

  void _clearTotalError() {
    if (_showTotalError) {
      setState(() => _showTotalError = false);
    }
  }

  String? _validatePercentage(String? value) {
    final percent = int.tryParse(value?.trim() ?? '');
    if (percent == null || percent < 0 || percent > 100) {
      return 'Enter a whole percentage from 0 to 100.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final drafts = _ruleDrafts[_selectedTab];
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: _selectedTab,
      child: AlertDialog(
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        title: const Text('Custom Rule'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              TabBar(
                tabs: const [
                  Tab(text: '2 rule'),
                  Tab(text: '3 rule'),
                ],
                onTap: _selectTab,
              ),
              Form(
                key: _formKey,
                child: Column(
                  spacing: AppSpacing.md,
                  children: [
                    for (final draft in drafts)
                      TextFormField(
                        key: ObjectKey(draft),
                        controller: draft.controller,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: draft.group.name,
                          suffixText: '%',
                          errorMaxLines: 3,
                        ),
                        onChanged: (_) => _clearTotalError(),
                        validator: _validatePercentage,
                      ),
                  ],
                ),
              ),
              if (_showTotalError)
                Text(
                  'Percentages must add up to 100%.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: _apply, child: const Text('Apply')),
        ],
      ),
    );
  }
}

class _AllocationDraft {
  _AllocationDraft(this.group)
    : controller = TextEditingController(text: formatPercent(group.percent));

  final BudgetAllocation group;
  final TextEditingController controller;

  BudgetAllocation toAllocation() => (
    type: group.type,
    name: group.name,
    percent: int.parse(controller.text.trim()).toDouble(),
    color: group.color,
    amount: group.amount,
  );
}
