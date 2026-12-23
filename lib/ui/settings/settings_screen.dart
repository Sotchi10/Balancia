import 'package:flutter/material.dart';

import '../../data/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/app_layout.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onBudget, this.onSettings});

  final VoidCallback onBudget;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return PageBody(
      width: 600,
      onSettings: onSettings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader('Settings'),
          const SizedBox(height: AppSpacing.xl),
          const _ProfileCard(),
          const SizedBox(height: AppSpacing.lg),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('Budget settings'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onBudget,
                ),
                const Divider(
                  height: 1,
                  indent: AppSpacing.lg,
                  endIndent: AppSpacing.lg,
                ),
                const ListTile(
                  leading: Icon(Icons.attach_money_rounded),
                  title: Text('Currency'),
                  trailing: Text(appCurrency),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return const Panel(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          child: Text(profileInitial),
        ),
        title: Text('Local profile'),
      ),
    );
  }
}
