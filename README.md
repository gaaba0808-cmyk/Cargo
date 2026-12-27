# Карго

Гадаадаас ирж буй ачааг бүртгэж, явцыг нь хянах Flutter апп.
Хэрэглэгч ачаагаа бүртгүүлж хянана, админ жинлэж, төлөвийг нь урагшлуулна.

## Дэлгэцүүд

<img src="docs/login.png" width="180" alt="Нэвтрэх">
<img src="docs/customer.png" width="180" alt="Хэрэглэгчийн жагсаалт">
<img src="docs/admin.png" width="180" alt="Админы жагсаалт">
<img src="docs/weight.png" width="180" alt="Жин бүртгэх">
<img src="docs/detail.png" width="180" alt="Төлөвийн түүх">

## Ажиллуулах

Flutter 3.50, Dart 3.14, Android утас эсвэл emulator, интернэт хэрэгтэй.

```
flutter pub get
flutter run
flutter test
flutter build apk --release
```

## Туршилтын админ

Утас: `99000000`, нууц үг: `admin123`

## Тариф

Оюутны код: **22B1NUM5487**

Сүүлийн цифр 7: 2500 + 100 × 7 = **3200₮/кг**, доод үнэ 3000₮.

## Хавтасны бүтэц

- `lib/domain`: загвар, дүрэм (төлөв, үнэ, шалгалт, эрх)
- `lib/data`: Firebase, SQLite-тай харилцах код
- `lib/state`: Provider-ийн төлөв
- `lib/ui`: дэлгэцүүд
- `lib/router.dart`: go_router, ролийн хамгаалалт

## Өгөгдөл хадгалалт

- **Firestore** бол үндсэн сан: `users/{uid}`, `shipments/{трак код}`. Бүх бичилт энд хийгдэнэ.
- **SQLite** бол утсан дээрх хуулбар: интернэтгүй үед сүүлийн өгөгдлийг харуулна.
- **Firebase Auth** нууц үгийг хадгална. SQLite-д зөвхөн PBKDF2 hash байна.
- Ролийг `firestore.rules` хамгаална. Админ ролийг зөвхөн Firebase console-оос өгнө.

## Хийж амжаагүй зүйл

- Интернэтгүй үед зөвхөн харах боломжтой, ачаа нэмэх, засах боломжгүй.
- Өөр утаснаас хийсэн өөрчлөлт «Шинэчлэх» товч дарахад харагдана.
- Security Rules-ийн автомат тест repo-д ороогүй.
- Release APK debug түлхүүрээр гарын үсэглэгдсэн.

## AI ашигласан байдал

Claude Code-оор төслийн бүтэц, `lib` доторх код, Security Rules, тестүүд, README-г бичүүлсэн.
