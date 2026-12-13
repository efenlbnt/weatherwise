import 'package:weatherwise/core/error/app_failure.dart';

/// Outcome of a repository call.
sealed class Result<T> {
  const new();
}

final class Success<T> extends Result<T> {
  const new(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const new(this.failure);

  final AppFailure failure;
}
