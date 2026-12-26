/// Формын шалгалтууд. Зөв бол null, буруу бол алдааны мессеж буцаана.
/// Давхардлыг эндээс биш, өгөгдлийн сангаас шалгана.
library;

const int maxWeightGrams = 1000 * 1000;

final _phonePattern = RegExp(r'^[6-9][0-9]{7}$');
final _trackPattern = RegExp(r'^[A-Z0-9]{8,20}$');
final _weightPattern = RegExp(r'^[0-9]{1,4}([.,][0-9]{1,3})?$');

String? validatePhone(String? value) =>
    _phonePattern.hasMatch((value ?? '').trim())
    ? null
    : 'Утас 8 оронтой, 6–9-өөр эхэлнэ';

String? validatePassword(String? value) =>
    (value ?? '').length >= 6 ? null : 'Нууц үг хамгийн багадаа 6 тэмдэгт';

/// Трак кодыг хадгалахаас өмнө том үсгэнд шилжүүлнэ.
String normalizeTrackCode(String value) => value.trim().toUpperCase();

String? validateTrackCode(String? value) =>
    _trackPattern.hasMatch(normalizeTrackCode(value ?? ''))
    ? null
    : 'Трак код 8–20 тэмдэгт, зөвхөн латин үсэг, тоо';

/// "2.5" кг -> 2500 грамм. Буруу бичсэн эсвэл хязгаараас гарсан бол null.
int? parseWeightGrams(String value) {
  final text = value.trim();
  if (!_weightPattern.hasMatch(text)) return null;
  final parts = text.split(RegExp('[.,]'));
  final fraction = parts.length == 2 ? parts[1].padRight(3, '0') : '0';
  final grams = int.parse(parts[0]) * 1000 + int.parse(fraction);
  return grams > 0 && grams <= maxWeightGrams ? grams : null;
}

String? validateWeight(String? value) => parseWeightGrams(value ?? '') == null
    ? 'Жин 0-ээс их, 1000 кг хүртэл (таслалаас хойш 3 орон)'
    : null;

String? validateRequired(String? value) =>
    (value ?? '').trim().isEmpty ? 'Заавал бөглөнө' : null;
