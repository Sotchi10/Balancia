import 'package:flutter/material.dart';

import '../../data/budget_presets.dart';
import '../../data/app_settings.dart';
import '../../models/budget.dart';
import '../../models/category.dart';
import '../../services/balancia_session.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/app_format.dart';
import '../widgets/app_layout.dart';
import 'budget_preview.dart';
import 'custom_rule_dialog.dart';

const _maxIncomeCents = 9007199254740991;

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({
    super.key,
    required this.session,
    required this.budget,
    required this.monthlyIncome,
    required this.additionalIncome,
    required this.onSaved,
    this.onSettings,
  });

  final BalanciaSession session;
  final Budget budget;
  final double monthlyIncome;
  final double additionalIncome;
  final VoidCallback onSaved;
  final VoidCallback? onSettings;

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late BudgetMethod? _selectedPreset;
  late final TextEditingController _income;
  late Map<BudgetType, String> _percentages;
  List<BudgetAllocation>? _customGroups;

  @override
  void initState() {
    super.initState();
    final budget = widget.budget;
    _income = TextEditingController(
      text: widget.monthlyIncome.toStringAsFixed(2),
    );
    _selectedPreset = budget.isCustom
        ? null
        : budgetMethods.firstWhere((method) => method.rule == budget.rule);
    _setPercentages(budget.percentages);
    if (budget.isCustom) {
      _customGroups = [
        for (final entry in budget.percentages.entries)
          budgetAllocation(entry.key, entry.value, null),
      ];
    }
  }

  @override
  void didUpdateWidget(BudgetScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.monthlyIncome != widget.monthlyIncome &&
        double.tryParse(_income.text.trim()) == oldWidget.monthlyIncome) {
      _income.text = widget.monthlyIncome.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _income.dispose();
    super.dispose();
  }

  void _setPercentages(Map<BudgetType, double> percentages) {
    _percentages = {
      for (final entry in percentages.entries)
        entry.key: formatPercent(entry.value),
    };
  }

  void _selectPreset(BudgetMethod preset) {
    if (_selectedPreset == preset) return;
    setState(() {
      _selectedPreset = preset;
      _setPercentages(preset.percentages);
    });
  }

  Future<void> _openCustomRule() async {
    FocusScope.of(context).unfocus();
    final groups = await showDialog<List<BudgetAllocation>>(
      context: context,
      builder: (_) => CustomRuleDialog(appliedGroups: _customGroups),
    );
    if (groups == null || !mounted) return;
    setState(() {
      _customGroups = groups;
      _selectedPreset = null;
      _setPercentages({for (final group in groups) group.type: group.percent});
    });
  }

  Budget _draftBudget() {
    double percent(BudgetType type, double fallback) {
      final input = _percentages[type];
      return input == null
          ? fallback
          : double.tryParse(input.trim()) ?? double.nan;
    }

    return Budget(
      month: widget.budget.month,
      year: widget.budget.year,
      rule: _percentages.containsKey(BudgetType.spending)
          ? BudgetRule.spendingSavings
          : BudgetRule.needsWantsSavings,
      spendingPercent: percent(BudgetType.spending, 75),
      needsPercent: percent(BudgetType.needs, 50),
      wantsPercent: percent(BudgetType.wants, 30),
      savingsPercent: percent(BudgetType.savings, 0),
      isCustom: _selectedPreset == null,
    );
  }

  double? _readIncome() {
    final income = double.tryParse(_income.text.trim());
    if (income == null ||
        !income.isFinite ||
        income < 0 ||
        income * 100 > _maxIncomeCents) {
      return null;
    }
    final cents = income * 100;
    return (cents - cents.round()).abs() <= 0.000001 ? income : null;
  }

  List<BudgetAllocation> _previewAllocations() {
    final budget = _draftBudget();
    final income = _readIncome();
    var amounts = <BudgetType, double>{};
    if (income != null) {
      try {
        amounts = widget.session.budgets.allocate(
          budget,
          income + widget.additionalIncome,
        );
      } on Exception {
        // Leave amounts blank while percentages are being edited.
      }
    }
    return [
      for (final entry in budget.percentages.entries)
        budgetAllocation(entry.key, entry.value, amounts[entry.key]),
    ];
  }

  void _saveBudget() {
    FocusScope.of(context).unfocus();
    final income = _readIncome();
    if (income == null) {
      _showMessage(
        'Enter a valid monthly income with up to two decimal places.',
      );
      return;
    }
    try {
      widget.session.saveBudget(_draftBudget(), income);
    } on Exception catch (error) {
      _showMessage(validationMessage(error));
      return;
    }
    widget.onSaved();
    _showMessage('Budget saved.');
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final preset = _selectedPreset;

    return PageBody(
      onSettings: widget.onSettings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            'Budget settings',
            period: MaterialLocalizations.of(context).formatMonthYear(
              DateTime(widget.budget.year, widget.budget.month),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text('Choose how to divide your monthly income.'),
          const SizedBox(height: AppSpacing.xl),
          TwoColumnLayout(
            leading: _BudgetSetup(
              preset: preset,
              income: _income,
              additionalIncome: widget.additionalIncome,
              onIncomeChanged: (_) => setState(() {}),
              onPresetChanged: _selectPreset,
              onCustomRule: _openCustomRule,
            ),
            trailing: _AllocationSummary(
              key: ValueKey(preset),
              isCustom: preset == null,
              groups: _previewAllocations(),
              percentages: _percentages,
              onPercentageChanged: (type, value) =>
                  setState(() => _percentages[type] = value),
              onSave: _saveBudget,
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetSetup extends StatelessWidget {
  const _BudgetSetup({
    required this.preset,
    required this.income,
    required this.additionalIncome,
    required this.onIncomeChanged,
    required this.onPresetChanged,
    required this.onCustomRule,
  });

  final BudgetMethod? preset;
  final TextEditingController income;
  final double additionalIncome;
  final ValueChanged<String> onIncomeChanged;
  final ValueChanged<BudgetMethod> onPresetChanged;
  final VoidCallback onCustomRule;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Monthly income', style: text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: income,
          onChanged: onIncomeChanged,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixText: r'$ ',
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelText: 'Monthly income in $appCurrency',
          ),
        ),
        if (additionalIncome > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Additional income this month: ${formatMoney(additionalIncome)}',
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Text('Budgeting method', style: text.titleMedium),
        for (final method in budgetMethods) ...[
          const SizedBox(height: AppSpacing.sm),
          _MethodTile(
            label: method.label,
            description: method.description,
            selected: preset == method,
            onTap: () => onPresetChanged(method),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        _MethodTile(
          label: 'Custom Rule',
          description: 'Set your own percentages',
          selected: preset == null,
          onTap: onCustomRule,
        ),
      ],
    );
  }
}

class _AllocationSummary extends StatelessWidget {
  const _AllocationSummary({
    super.key,
    required this.isCustom,
    required this.groups,
    required this.percentages,
    required this.onPercentageChanged,
    required this.onSave,
  });

  final bool isCustom;
  final List<BudgetAllocation> groups;
  final Map<BudgetType, String> percentages;
  final void Function(BudgetType, String) onPercentageChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isCustom ? 'Custom allocation' : 'Customize allocation',
                style: text.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(appCurrency, style: text.labelMedium?.copyWith(color: muted)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Panel(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            children: [
              for (final (index, group) in groups.indexed) ...[
                if (index > 0) const Divider(height: 1),
                _AllocationRow(
                  group: group,
                  percentage: percentages[group.type]!,
                  onChanged: isCustom
                      ? null
                      : (value) => onPercentageChanged(group.type, value),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: Text('Total allocation target', style: text.bodyMedium),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('100%', style: text.titleSmall?.copyWith(color: forest)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: lime,
            foregroundColor: ink,
          ),
          onPressed: onSave,
          child: const Text('Save budget'),
        ),
      ],
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: selected ? forest : line),
    );
    final indicator = Icon(
      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      color: selected ? forest : muted,
      size: 20,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(description, style: text.bodySmall),
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? const Color(0xFFEAF4DC) : Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                indicator,
                Expanded(child: content),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.group,
    required this.percentage,
    this.onChanged,
  });

  final BudgetAllocation group;
  final String percentage;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        spacing: AppSpacing.sm,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Icon(Icons.circle, size: 8, color: group.color),
              Expanded(child: Text(group.name, style: text.titleSmall)),
              Flexible(
                child: Text(
                  group.amount,
                  textAlign: TextAlign.end,
                  style: text.titleSmall,
                ),
              ),
            ],
          ),
          if (onChanged == null) Text('$percentage%', style: text.bodyMedium),
          if (onChanged != null)
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 48 + MediaQuery.textScalerOf(context).scale(48),
                child: Semantics(
                  label: '${group.name} allocation percentage',
                  child: TextFormField(
                    initialValue: percentage,
                    onChanged: onChanged,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      suffixText: '%',
                    ),
                    style: text.bodyLarge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
