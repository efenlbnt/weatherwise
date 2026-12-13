/// Why a repository call failed.
sealed class AppFailure {
  const new();
}

/// No connection, timeout or another transport-level problem.
final class NetworkFailure extends AppFailure {
  const new();
}

/// The server answered with an error status.
final class ServerFailure extends AppFailure {
  const new();
}

/// The response could not be turned into domain models.
final class ParsingFailure extends AppFailure {
  const new();
}

final class UnknownFailure extends AppFailure {
  const new();
}
