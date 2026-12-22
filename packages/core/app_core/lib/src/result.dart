import 'package:app_core/src/failure.dart';
import 'package:meta/meta.dart';

/// The outcome of an operation that can fail. Handle both cases with a
/// `switch`.
@immutable
sealed class Result<T> {
  const new();
}

final class Success<T> extends Result<T> {
  const new(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Success<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

final class Err<T> extends Result<T> {
  const new(this.failure);

  final Failure failure;

  @override
  String toString() => 'Err($failure)';
}
