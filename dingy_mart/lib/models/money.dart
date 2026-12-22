/// Formats cents as dollars: 129900 → `$1,299`, 1950 → `$19.50`.
String formatMoney(int cents) {
  final dollars = (cents ~/ 100).toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]},',
  );
  final rest = cents % 100;
  return rest == 0
      ? '\$$dollars'
      : '\$$dollars.${rest.toString().padLeft(2, '0')}';
}
