import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';

void main() {
  late ProfileCubit cubit;

  setUp(() => cubit = ProfileCubit());
  tearDown(() => cubit.close());

  test('saves a trimmed name and email', () {
    expect(cubit.update(name: ' Sam ', email: ' sam@example.com '), isTrue);
    expect(cubit.state.name, 'Sam');
    expect(cubit.state.email, 'sam@example.com');
  });

  test('refuses an empty name or a malformed email', () {
    final before = cubit.state;
    expect(cubit.update(name: ' ', email: 'sam@example.com'), isFalse);
    expect(cubit.update(name: 'Sam', email: 'sam'), isFalse);
    expect(cubit.state, before);
  });

  test('switches the reminders', () {
    cubit.enableReminders(enabled: false);
    expect(cubit.state.remindersEnabled, isFalse);
    expect(cubit.state.name, 'Alex Morgan');
  });
}
