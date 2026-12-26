/// Оюутны кодын сүүлийн цифр.
const int studentCodeLastDigit = 7;

/// 1 кг-ийн тариф, төгрөгөөр: 2500 + 100 × 7 = 3200.
const int tariffPerKg = 2500 + 100 * studentCodeLastDigit;

/// Хамгийн бага үнэ, төгрөгөөр.
const int minimumPrice = 3000;

/// Үнэ = жин × тариф, бүхэл төгрөгт дугуйлна, доод тал нь [minimumPrice].
///
/// Жинг граммаар (бүхэл тоо) авдаг тул double-ийн нарийвчлалын алдаа гарахгүй.
/// 500 нэмж 1000-д бүхлээр хуваах нь ойрын бүхэл төгрөгт дугуйлж байгаа хэрэг.
int calculatePrice(int weightGrams, {int tariff = tariffPerKg}) {
  final price = (weightGrams * tariff + 500) ~/ 1000;
  return price < minimumPrice ? minimumPrice : price;
}
