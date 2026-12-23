import 'package:flutter_bloc/flutter_bloc.dart';

typedef Profile = ({String name, String email, bool remindersEnabled});

/// The demo profile, in memory until the page reloads. Phase 3 connects it to
/// the signed-in account.
class ProfileCubit extends Cubit<Profile> {
  new()
    : super((
        name: 'Alex Morgan',
        email: 'alex@example.com',
        remindersEnabled: true,
      ));

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+$');

  /// Returns whether [name] and [email] are valid. If not, nothing changes.
  bool update({required String name, required String email}) {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty || !_email.hasMatch(trimmedEmail)) return false;
    emit((
      name: trimmedName,
      email: trimmedEmail,
      remindersEnabled: state.remindersEnabled,
    ));
    return true;
  }

  void rename(String name) => emit((
    name: name,
    email: state.email,
    remindersEnabled: state.remindersEnabled,
  ));

  void enableReminders({required bool enabled}) =>
      emit((name: state.name, email: state.email, remindersEnabled: enabled));
}
