import 'package:flutter/material.dart';

import '../../data/app_settings.dart';
import '../theme/app_theme.dart';
import 'app_components.dart';

class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.child,
    this.width = 1000,
    this.onSettings,
  });

  final Widget child;
  final double width;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    const pagePadding = EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xl,
      AppSpacing.lg,
      AppSpacing.xxl,
    );

    final onSettings = this.onSettings;
    return SafeArea(
      child: SingleChildScrollView(
        primary: false,
        padding: pagePadding,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: SizedBox(
              width: double.infinity,
              child: onSettings == null
                  ? child
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.xl,
                      children: [
                        _MainPageHeader(onSettings: onSettings),
                        child,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MainPageHeader extends StatelessWidget {
  const _MainPageHeader({required this.onSettings});

  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Align(alignment: Alignment.centerLeft, child: Brand()),
        ),
        IconButton(
          tooltip: 'Open settings',
          onPressed: onSettings,
          icon: const CircleAvatar(
            radius: 16,
            backgroundColor: ink,
            foregroundColor: Colors.white,
            child: Text(profileInitial),
          ),
        ),
      ],
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader(this.title, {super.key, this.period, this.onPeriodTap});

  final String title;
  final String? period;
  final VoidCallback? onPeriodTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        Text(title, style: text.headlineMedium),
        if (period case final period?)
          if (onPeriodTap == null)
            Pill(period, color: Colors.white, textColor: muted)
          else
            ActionChip(
              label: Text(period),
              avatar: const Icon(Icons.calendar_today_outlined),
              tooltip: 'Choose reporting month',
              onPressed: onPeriodTap,
            ),
      ],
    );
  }
}

class TwoColumnLayout extends StatelessWidget {
  const TwoColumnLayout({
    super.key,
    required this.leading,
    required this.trailing,
  });

  final Widget leading;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xl,
            children: [leading, trailing],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: leading),
            const SizedBox(width: AppSpacing.xl),
            Expanded(flex: 3, child: trailing),
          ],
        );
      },
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          onPressed: onAction,
          child: Text(action),
        ),
      ],
    );
  }
}
