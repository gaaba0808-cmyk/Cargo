/// Хэрэглэгчид шууд харуулж болох мессежтэй алдаа.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Серверт хүрч чадаагүй. Уншихдаа SQLite хуулбарыг ашиглана.
class OfflineException extends AppException {
  const OfflineException() : super('Интернэт холболтоо шалгана уу');
}
