// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get today => 'Today';

  @override
  String get tasks => 'Tasks';

  @override
  String get focus => 'Focus';

  @override
  String get insights => 'Insights';

  @override
  String get settings => 'Settings';

  @override
  String get emptyPlan =>
      'Nothing scheduled right now. Rest or add a small task.';
}
