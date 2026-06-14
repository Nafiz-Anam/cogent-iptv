sealed class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.stackTrace,
  });

  final String message;
  final String? code;
  final StackTrace? stackTrace;

  @override
  String toString() => 'AppException($code): $message';
}

class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.stackTrace,
    this.statusCode,
  });

  final int? statusCode;
}

class ParseException extends AppException {
  const ParseException({
    required super.message,
    super.code,
    super.stackTrace,
    this.line,
  });

  final int? line;
}

class PlayerException extends AppException {
  const PlayerException({
    required super.message,
    super.code,
    super.stackTrace,
    this.streamUrl,
  });

  final String? streamUrl;
}

class StorageException extends AppException {
  const StorageException({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.code,
    super.stackTrace,
  });
}
