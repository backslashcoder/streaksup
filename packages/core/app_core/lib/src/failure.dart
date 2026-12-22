/// Why an operation did not succeed.
///
/// [message] is for logs and debugging. Presentation chooses the text that
/// users see from the type of the failure.
sealed class Failure {
  const new(this.message);

  final String message;

  @override
  String toString() {
    // Spelled out because runtimeType is unreadable in obfuscated builds.
    final kind = switch (this) {
      NetworkFailure() => 'NetworkFailure',
      AuthFailure() => 'AuthFailure',
      NotFoundFailure() => 'NotFoundFailure',
      ConflictFailure() => 'ConflictFailure',
      ValidationFailure() => 'ValidationFailure',
      UnexpectedFailure() => 'UnexpectedFailure',
    };
    return '$kind: $message';
  }
}

/// The server could not be reached, or did not answer in time.
final class NetworkFailure extends Failure {
  const new(super.message);
}

/// The session is missing or expired, or the credentials were rejected.
final class AuthFailure extends Failure {
  const new(super.message);
}

final class NotFoundFailure extends Failure {
  const new(super.message);
}

/// The change clashes with a record that already exists.
final class ConflictFailure extends Failure {
  const new(super.message);
}

/// The input breaks a domain rule.
final class ValidationFailure extends Failure {
  const new(super.message);
}

final class UnexpectedFailure extends Failure {
  const new(super.message);
}
