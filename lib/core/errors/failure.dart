import 'app_exception.dart';

sealed class Failure {
  const Failure(this.message);
  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

class PlayerFailure extends Failure {
  const PlayerFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}

Failure failureFromException(AppException e) => switch (e) {
      NetworkException() => NetworkFailure(e.message),
      ParseException() => ParseFailure(e.message),
      PlayerException() => PlayerFailure(e.message),
      StorageException() => StorageFailure(e.message),
      CacheException() => CacheFailure(e.message),
    };
