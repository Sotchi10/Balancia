String formatMoney(double amount) {
  final sign = amount < 0 ? '−' : '';
  return '$sign\$${amount.abs().toStringAsFixed(2)}';
}

String formatPercent(double percent) => percent == percent.truncate()
    ? percent.toInt().toString()
    : percent.toString();

String validationMessage(Exception error) =>
    error.toString().replaceFirst('Exception: ', '');
