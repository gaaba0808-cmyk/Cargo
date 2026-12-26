/// 12500 -> "12,500₮". Үнэ бодогдоогүй бол "Жинлээгүй".
String formatPrice(int? price) => price == null
    ? 'Жинлээгүй'
    : '${price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',')}₮';

/// 2500 -> "2.5 кг"
String formatWeight(int? grams) =>
    grams == null ? 'Жинлээгүй' : '${_trimZeros(grams / 1000)} кг';

String _trimZeros(double kg) =>
    kg.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} '
      '${two(d.hour)}:${two(d.minute)}';
}
