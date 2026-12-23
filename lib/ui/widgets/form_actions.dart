import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FormActions extends StatelessWidget {
  const FormActions({super.key, required this.saveLabel, required this.onSave});

  final String saveLabel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    void closeForm() {
      Navigator.pop(context);
    }

    final cancel = OutlinedButton(
      onPressed: closeForm,
      child: const Text('Cancel'),
    );
    final save = FilledButton(
      onPressed: onSave,
      child: Text(saveLabel, textAlign: TextAlign.center),
    );
    final textScaler = MediaQuery.textScalerOf(context);
    final rowWidth = 72 + textScaler.scale(212);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < rowWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [save, cancel],
          );
        }
        return Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(child: cancel),
            Expanded(flex: 2, child: save),
          ],
        );
      },
    );
  }
}
