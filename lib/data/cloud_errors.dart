import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../domain/app_exception.dart';

/// Firebase руу хандаж, түүний алдааг ойлгомжтой [AppException] болгоно.
Future<T> guardCloud<T>(Future<T> Function() action) async {
  try {
    return await action().timeout(const Duration(seconds: 15));
  } on TimeoutException {
    throw const OfflineException();
  } on FirebaseException catch (e) {
    throw switch (e.code) {
      'unavailable' ||
      'deadline-exceeded' ||
      'network-request-failed' => const OfflineException(),
      'permission-denied' || 'unauthenticated' => const AppException(
        'Эрх хүрэлцэхгүй байна. Гараад дахин нэвтэрнэ үү',
      ),
      'email-already-in-use' => const AppException('Энэ утас бүртгэлтэй байна'),
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => const AppException('Утас эсвэл нууц үг буруу байна'),
      'too-many-requests' => const AppException(
        'Хэт олон оролдлого хийлээ. Түр хүлээнэ үү',
      ),
      _ => AppException('Серверийн алдаа: ${e.code}'),
    };
  }
}
