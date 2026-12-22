import 'package:flutter/widgets.dart';

/// The icons a habit can have. The [name] is what the database stores, so
/// never rename a value.
enum HabitIcon {
  star(IconData(0xe46a, fontFamily: _family, fontPackage: _package)),
  heart(IconData(0xe2a8, fontFamily: _family, fontPackage: _package)),
  pulse(IconData(0xe2ac, fontFamily: _family, fontPackage: _package)),
  strength(IconData(0xe0b6, fontFamily: _family, fontPackage: _package)),
  run(IconData(0xe730, fontFamily: _family, fontPackage: _package)),
  walk(IconData(0xe73a, fontFamily: _family, fontPackage: _package)),
  bike(IconData(0xe734, fontFamily: _family, fontPackage: _package)),
  swim(IconData(0xe736, fontFamily: _family, fontPackage: _package)),
  yoga(IconData(0xed5c, fontFamily: _family, fontPackage: _package)),
  meditate(IconData(0xe6cc, fontFamily: _family, fontPackage: _package)),
  pray(IconData(0xecc8, fontFamily: _family, fontPackage: _package)),
  water(IconData(0xe210, fontFamily: _family, fontPackage: _package)),
  vitamins(IconData(0xe700, fontFamily: _family, fontPackage: _package)),
  teeth(IconData(0xe9cc, fontFamily: _family, fontPackage: _package)),
  shower(IconData(0xe776, fontFamily: _family, fontPackage: _package)),
  sleep(IconData(0xe330, fontFamily: _family, fontPackage: _package)),
  wakeUp(IconData(0xe472, fontFamily: _family, fontPackage: _package)),
  bed(IconData(0xe0cc, fontFamily: _family, fontPackage: _package)),
  fruit(IconData(0xee40, fontFamily: _family, fontPackage: _package)),
  vegetables(IconData(0xed38, fontFamily: _family, fontPackage: _package)),
  meal(IconData(0xe262, fontFamily: _family, fontPackage: _package)),
  cook(IconData(0xeaa4, fontFamily: _family, fontPackage: _package)),
  coffee(IconData(0xe1c2, fontFamily: _family, fontPackage: _package)),
  noAlcohol(IconData(0xe6b2, fontFamily: _family, fontPackage: _package)),
  noSmoking(IconData(0xed92, fontFamily: _family, fontPackage: _package)),
  lessScreen(IconData(0xee46, fontFamily: _family, fontPackage: _package)),
  read(IconData(0xe0e6, fontFamily: _family, fontPackage: _package)),
  study(IconData(0xe62c, fontFamily: _family, fontPackage: _package)),
  language(IconData(0xe4a2, fontFamily: _family, fontPackage: _package)),
  think(IconData(0xe74e, fontFamily: _family, fontPackage: _package)),
  idea(IconData(0xe2dc, fontFamily: _family, fontPackage: _package)),
  code(IconData(0xe1bc, fontFamily: _family, fontPackage: _package)),
  work(IconData(0xe0ee, fontFamily: _family, fontPackage: _package)),
  focus(IconData(0xe47c, fontFamily: _family, fontPackage: _package)),
  timer(IconData(0xe492, fontFamily: _family, fontPackage: _package)),
  journal(IconData(0xe63e, fontFamily: _family, fontPackage: _package)),
  write(IconData(0xe3b2, fontFamily: _family, fontPackage: _package)),
  email(IconData(0xe214, fontFamily: _family, fontPackage: _package)),
  tasks(IconData(0xe186, fontFamily: _family, fontPackage: _package)),
  clean(IconData(0xec54, fontFamily: _family, fontPackage: _package)),
  home(IconData(0xe2c2, fontFamily: _family, fontPackage: _package)),
  plant(IconData(0xebae, fontFamily: _family, fontPackage: _package)),
  pet(IconData(0xe648, fontFamily: _family, fontPackage: _package)),
  save(IconData(0xea04, fontFamily: _family, fontPackage: _package)),
  budget(IconData(0xe68a, fontFamily: _family, fontPackage: _package)),
  family(IconData(0xe68e, fontFamily: _family, fontPackage: _package)),
  call(IconData(0xe3b8, fontFamily: _family, fontPackage: _package)),
  smile(IconData(0xe436, fontFamily: _family, fontPackage: _package)),
  music(IconData(0xe33c, fontFamily: _family, fontPackage: _package)),
  guitar(IconData(0xea8a, fontFamily: _family, fontPackage: _package)),
  paint(IconData(0xe6f0, fontFamily: _family, fontPackage: _package)),
  photo(IconData(0xe10e, fontFamily: _family, fontPackage: _package)),
  play(IconData(0xe26e, fontFamily: _family, fontPackage: _package)),
  travel(IconData(0xe288, fontFamily: _family, fontPackage: _package)),
  nature(IconData(0xe6da, fontFamily: _family, fontPackage: _package));

  new(this.data);

  /// The icon stored as [key]. An unknown key, such as one written by a newer
  /// version of the app, gives [star].
  factory fromKey(String key) => values.asNameMap()[key] ?? star;

  static const _family = 'PhosphorFill';
  static const _package = 'design_system';

  final IconData data;
}
