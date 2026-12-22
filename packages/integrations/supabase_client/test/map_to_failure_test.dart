import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_client/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  void expectFailure<F extends Failure>(Object error) =>
      expect(mapToFailure(error), isA<F>(), reason: '$error');

  PostgrestException postgrest(String? code) =>
      PostgrestException(message: 'message', code: code);

  test('connection problems become NetworkFailure', () {
    expectFailure<NetworkFailure>(const SocketException('offline'));
    expectFailure<NetworkFailure>(TimeoutException('slow'));
    expectFailure<NetworkFailure>(ClientException('connection closed'));
    expectFailure<NetworkFailure>(AuthRetryableFetchException());
  });

  test('auth problems become AuthFailure', () {
    expectFailure<AuthFailure>(const AuthException('invalid credentials'));
    expectFailure<AuthFailure>(postgrest('PGRST301'));
    expectFailure<AuthFailure>(postgrest('PGRST303'));
    expectFailure<AuthFailure>(postgrest('42501'));
  });

  test('database errors keep their meaning', () {
    expectFailure<NotFoundFailure>(postgrest('PGRST116'));
    expectFailure<ConflictFailure>(postgrest('23505'));
    expectFailure<ValidationFailure>(postgrest('23502'));
    expectFailure<ValidationFailure>(postgrest('23514'));
    expectFailure<ValidationFailure>(postgrest('P0001'));
  });

  test('anything else becomes UnexpectedFailure', () {
    expectFailure<UnexpectedFailure>(postgrest('XX000'));
    expectFailure<UnexpectedFailure>(postgrest(null));
    expectFailure<UnexpectedFailure>(const FormatException('bad json'));
  });
}
