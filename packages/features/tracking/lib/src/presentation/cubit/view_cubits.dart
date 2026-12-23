import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';

/// The week that the weekly charts show.
enum ChartPeriod {
  last(0),
  previous(7),
  earlier(14);

  new(this.daysAgo);

  final int daysAgo;
}

/// Shared by the charts of the overview and the analytics page.
class ChartPeriodCubit extends Cubit<ChartPeriod> {
  new() : super(ChartPeriod.last);

  void select(ChartPeriod period) => emit(period);
}

typedef HabitFilter = ({bool archived, String search, HabitCategory? category});

/// The filter of the habit list. It survives a visit to another page.
class HabitFilterCubit extends Cubit<HabitFilter> {
  new() : super((archived: false, search: '', category: null));

  void showArchived({required bool archived}) => emit((
    archived: archived,
    search: state.search,
    category: state.category,
  ));

  void search(String text) =>
      emit((archived: state.archived, search: text, category: state.category));

  void selectCategory(HabitCategory? category) => emit((
    archived: state.archived,
    search: state.search,
    category: category,
  ));
}
