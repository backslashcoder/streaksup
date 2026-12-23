import 'package:app_core/app_core.dart';
import 'package:challenges/src/domain/entities/challenge.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ChallengeTab { active, discover, completed }

typedef ChallengesState = ({
  ChallengeTab tab,
  Map<Challenge, LocalDate> joined,
});

/// The joined challenges and the open tab, in memory until the page reloads.
/// Phase 7 stores them in Supabase.
class ChallengesCubit extends Cubit<ChallengesState> {
  new({required Clock clock})
    : _clock = clock,
      super((
        tab: ChallengeTab.active,
        joined: {Challenge.showUp: clock.today().addDays(-3)},
      ));

  final Clock _clock;

  void showTab(ChallengeTab tab) => emit((tab: tab, joined: state.joined));

  /// Starts [challenge] today, again if it expired.
  void join(Challenge challenge) => emit((
    tab: ChallengeTab.active,
    joined: {...state.joined, challenge: _clock.today()},
  ));
}
