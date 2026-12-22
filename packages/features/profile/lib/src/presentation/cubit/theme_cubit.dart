import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:profile/src/domain/entities/theme_preference.dart';
import 'package:profile/src/domain/repositories/preferences_repository.dart';

/// The theme choice for the whole app.
class ThemeCubit extends Cubit<ThemePreference> {
  new({required ThemePreference initial, required this._repository})
    : super(initial);

  final PreferencesRepository _repository;

  /// Applies [preference] at once, then saves it.
  ///
  /// If saving fails, the choice still holds until the app restarts, and the
  /// failure is reported through [addError].
  Future<void> select(ThemePreference preference) async {
    if (preference == state) return;
    emit(preference);
    final result = await _repository.saveThemePreference(preference);
    if (result case Err(:final failure) when !isClosed) addError(failure);
  }
}
