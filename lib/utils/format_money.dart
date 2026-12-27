double addMoney(double left, double right) {

  final leftCents = (left * 100).roundToDouble();
  final rightCents = (right * 100).roundToDouble();
  final totalCents = leftCents + rightCents;

  if (!totalCents.isFinite) {
    return left + right;
  }
  return totalCents / 100;
}

String formatMoney(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}

double? parseMoney(String input) {
  final text = input.trim();
  if (!RegExp(r'^-?(?:\d+\.?\d{0,2}|\.\d{1,2})$').hasMatch(text)) return null;
  final amount = double.tryParse(text);
  // Keep cents within the exact integer range on Flutter web.
  if (amount == null || !amount.isFinite || amount.abs() > 90071992547409) {
    return null;
  }
  return amount;
}
