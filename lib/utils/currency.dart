String formatTry(int kurus) {
  final absolute = kurus.abs();
  final whole = (absolute ~/ 100).toString();
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  final fractional = (absolute % 100).toString().padLeft(2, '0');
  final sign = kurus < 0 ? '−' : '';
  return '$sign₺$grouped,$fractional';
}
