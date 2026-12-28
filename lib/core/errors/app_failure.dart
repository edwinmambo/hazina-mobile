sealed class AppFailure {
  const new(this.message);

  final String message;
}

final class NetworkFailure extends AppFailure {
  const new(super.message, {this.statusCode});

  final int? statusCode;
}

final class CacheFailure extends AppFailure {
  const new(super.message);
}

final class UnknownFailure extends AppFailure {
  const new([super.message = 'An unexpected error occurred']);
}
