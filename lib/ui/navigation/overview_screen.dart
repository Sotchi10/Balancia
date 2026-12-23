import 'package:flutter/material.dart';

import '../../services/balancia_session.dart';
import '../budget/budget_screen.dart';
import '../home/home_screen.dart';
import '../settings/settings_screen.dart';
import '../theme/app_theme.dart';
import '../transactions/transaction_form_screen.dart';
import '../transactions/transaction_preview.dart';
import '../transactions/transactions_screen.dart';

enum _Tab {
  home('Home', Icons.home_outlined, Icons.home_rounded),
  budget('Budget', Icons.pie_chart_outline_rounded, Icons.pie_chart_rounded),
  transactions(
    'Transactions',
    Icons.receipt_long_outlined,
    Icons.receipt_long_rounded,
  ),
  settings('Settings', Icons.settings_outlined, Icons.settings_rounded);

  const _Tab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key, this.session});

  final BalanciaSession? session;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  late final _session = widget.session ?? BalanciaSession();
  DateTime _period = DateTime.now();
  _Tab _selectedTab = _Tab.home;

  void _selectTab(_Tab tab) => setState(() => _selectedTab = tab);
  void _refresh() => setState(() {});

  void _openBudget() => _selectTab(_Tab.budget);
  void _openSettings() => _selectTab(_Tab.settings);

  Future<void> _choosePeriod() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _period,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Choose a date in the reporting month',
    );
    if (date != null && mounted) {
      setState(() => _period = date);
    }
  }

  Future<void> _openTransaction([TransactionPreview? entry]) async {
    final now = DateTime.now();
    final date = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute<DateTime>(
        builder: (_) => TransactionFormScreen(
          transaction: entry?.transaction,
          session: _session,
          initialDate: DateUtils.isSameMonth(now, _period)
              ? now
              : DateTime(_period.year, _period.month),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      if (date != null) _period = date;
    });
  }

  void _deleteTransaction(TransactionPreview entry) {
    _session.transactions.deleteTransaction(entry.transaction.id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final month = _period.month;
    final year = _period.year;
    final periodLabel = MaterialLocalizations.of(context)
        .formatMonthYear(_period);
    final budget = _session.budgetFor(_period);
    final monthlyIncome = _session.regularIncomeFor(_period)?.amount ?? 0.0;
    final income = _session.reports.getTotalIncome(month, year);
    final expenses = _session.reports.getTotalExpenses(month, year);
    final availableBalance = _session.reports.getAvailableBalance(month, year);
    final transactions =
        _session.transactions.getMonthlyTransactions(month, year)
          ..sort((first, second) {
            final order = second.date.compareTo(first.date);
            return order != 0 ? order : second.id.compareTo(first.id);
          });
    final entries = [
      for (final transaction in transactions)
        TransactionPreview(
          transaction,
          transaction.categoryId == null
              ? null
              : _session.transactions.categories.getCategory(
                  transaction.categoryId!,
                ),
          budget.rule,
        ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedTab.index,
        children: [
          for (final tab in _Tab.values)
            switch (tab) {
              _Tab.home => HomeScreen(
                period: periodLabel,
                balance: availableBalance,
                income: income,
                expenses: expenses,
                recentTransactions: entries.take(3).toList(),
                budgetComparison: _session.reports.getBudgetVersusActual(
                  month,
                  year,
                ),
                onTransactions: () => _selectTab(_Tab.transactions),
                onBudget: _openBudget,
                onSettings: _openSettings,
                onTransaction: _openTransaction,
              ),
              _Tab.budget => BudgetScreen(
                key: ValueKey((year, month)),
                session: _session,
                budget: budget,
                monthlyIncome: monthlyIncome,
                additionalIncome: income - monthlyIncome,
                onSaved: _refresh,
                onSettings: _openSettings,
              ),
              _Tab.transactions => TransactionsScreen(
                entries: entries,
                balance: availableBalance,
                period: periodLabel,
                onPeriodTap: _choosePeriod,
                onAdd: _openTransaction,
                onTransaction: _openTransaction,
                onDelete: _deleteTransaction,
                onSettings: _openSettings,
              ),
              _Tab.settings => SettingsScreen(
                onBudget: _openBudget,
                onSettings: _openSettings,
              ),
            },
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 1),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: line)),
        ),
        child: Center(
          heightFactor: 1,
          child: SizedBox(
            width: 560,
            child: NavigationBar(
              elevation: 0,
              backgroundColor: Colors.white,
              indicatorColor: lime,
              selectedIndex: _selectedTab.index,
              onDestinationSelected: (index) => _selectTab(_Tab.values[index]),
              destinations: [
                for (final tab in _Tab.values)
                  NavigationDestination(
                    label: tab.label,
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
