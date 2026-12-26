import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

const _iterations = 20000;

/// Нууц үгийг PBKDF2-HMAC-SHA256-аар hash хийнэ.
/// Хадгалах хэлбэр: давталт$давс$hash. Нууц үг өөрөө хаана ч хадгалагдахгүй.
Future<String> hashPassword(String password) async {
  final random = Random.secure();
  final salt = Uint8List.fromList(
    List.generate(16, (_) => random.nextInt(256)),
  );
  final hash = await _derive(password, salt, _iterations);
  return '$_iterations\$${base64Encode(salt)}\$${base64Encode(hash)}';
}

Future<bool> verifyPassword(String password, String stored) async {
  final parts = stored.split(r'$');
  final hash = await _derive(
    password,
    base64Decode(parts[1]),
    int.parse(parts[0]),
  );
  return base64Encode(hash) == parts[2];
}

/// Олон давталттай тул дэлгэц гацаахгүйн тулд тусдаа isolate дээр ажиллуулна.
Future<Uint8List> _derive(String password, Uint8List salt, int iterations) =>
    Isolate.run(() => _pbkdf2(password, salt, iterations));

Uint8List _pbkdf2(String password, Uint8List salt, int iterations) {
  final hmac = Hmac(sha256, utf8.encode(password));
  var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(block);
  for (var i = 1; i < iterations; i++) {
    block = hmac.convert(block).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= block[j];
    }
  }
  return result;
}
