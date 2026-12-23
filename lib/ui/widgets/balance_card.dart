import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_components.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.currency,
    required this.available,
    required this.income,
    required this.expenses,
  });

  final String currency;
  final String available;
  final String income;
  final String expenses;

  @override
  Widget build(BuildContext context) {
    return Panel(
      color: ink,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            top: 38,
            right: -42,
            child: Container(
              width: 148,
              height: 148,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF263534), width: 15),
              ),
            ),
          ),
          _buildContent(context),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Pill(
                currency,
                color: const Color(0xFF293444),
                textColor: Colors.white,
              ),
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: lime,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Available to spend',
            style: text.bodyMedium?.copyWith(color: const Color(0xFFBAC8D8)),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                available,
                style: text.displaySmall?.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _BalanceDetail(
                  'Income',
                  income,
                  Icons.south_west_rounded,
                  iconColor: lime,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _BalanceDetail(
                  'Expenses',
                  expenses,
                  Icons.north_east_rounded,
                  iconColor: const Color.fromARGB(255, 255, 90, 90),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceDetail extends StatelessWidget {
  const _BalanceDetail(
    this.label,
    this.amount,
    this.icon, {
    required this.iconColor,
  });

  final String label;
  final String amount;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Panel(
      color: const Color(0xFF1D2939),
      radius: 12,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 14),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: text.bodySmall?.copyWith(color: const Color(0xFFBAC8D8)),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: text.titleMedium?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
