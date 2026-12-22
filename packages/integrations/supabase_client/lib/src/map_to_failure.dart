import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Converts anything a Supabase call throws into a [Failure].
Failure mapToFailure(Object error) => switch (error) {
  SocketException() ||
  TimeoutException() ||
  ClientException() ||
  AuthRetryableFetchException() => NetworkFailure('$error'),
  AuthException(:final message) => AuthFailure(message),
  PostgrestException() => _mapPostgrest(error),
  _ => UnexpectedFailure('$error'),
};

/// Codes: https://www.postgresql.org/docs/current/errcodes-appendix.html and
/// https://docs.postgrest.org/en/stable/references/errors.html
Failure _mapPostgrest(PostgrestException error) {
  final message = '${error.code}: ${error.message}';
  return switch (error.code) {
    // The JWT is missing, invalid or expired.
    'PGRST301' || 'PGRST302' || 'PGRST303' => AuthFailure(message),
    // Row Level Security or a missing grant refused the statement.
    '42501' => AuthFailure(message),
    // A single row was requested and none matched.
    'PGRST116' => NotFoundFailure(message),
    // Unique violation.
    '23505' => ConflictFailure(message),
    // Not-null and check violations, and exceptions raised by our triggers.
    '23502' || '23514' || 'P0001' => ValidationFailure(message),
    _ => UnexpectedFailure(message),
  };
}
