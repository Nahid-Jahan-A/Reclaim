// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class Categories extends Table with TableInfo<Categories, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Categories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE COLLATE NOCASE',
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  Categories createAlias(String alias) {
    return Categories(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  const Category({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(id: Value(id), name: Value(name));
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Category copyWith({String? id, String? name}) =>
      Category(id: id ?? this.id, name: name ?? this.name);
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category && other.id == this.id && other.name == this.name);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Preferences extends Table with TableInfo<Preferences, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Preferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY CHECK (id = 1)',
  );
  static const VerificationMeta _onboardingDoneMeta = const VerificationMeta(
    'onboardingDone',
  );
  late final GeneratedColumn<bool> onboardingDone = GeneratedColumn<bool>(
    'onboarding_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT FALSE',
    defaultValue: const CustomExpression('FALSE'),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'system\'',
    defaultValue: const CustomExpression('\'system\''),
  );
  static const VerificationMeta _baselineModeMeta = const VerificationMeta(
    'baselineMode',
  );
  late final GeneratedColumn<String> baselineMode = GeneratedColumn<String>(
    'baseline_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'balanced\'',
    defaultValue: const CustomExpression('\'balanced\''),
  );
  static const VerificationMeta _goalsMeta = const VerificationMeta('goals');
  late final GeneratedColumn<String> goals = GeneratedColumn<String>(
    'goals',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _workdaysMeta = const VerificationMeta(
    'workdays',
  );
  late final GeneratedColumn<String> workdays = GeneratedColumn<String>(
    'workdays',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[1,2,3,4,5]\'',
    defaultValue: const CustomExpression('\'[1,2,3,4,5]\''),
  );
  static const VerificationMeta _arrivalMinuteMeta = const VerificationMeta(
    'arrivalMinute',
  );
  late final GeneratedColumn<int> arrivalMinute = GeneratedColumn<int>(
    'arrival_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1080',
    defaultValue: const CustomExpression('1080'),
  );
  static const VerificationMeta _quietStartMeta = const VerificationMeta(
    'quietStart',
  );
  late final GeneratedColumn<int> quietStart = GeneratedColumn<int>(
    'quiet_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1320',
    defaultValue: const CustomExpression('1320'),
  );
  static const VerificationMeta _quietEndMeta = const VerificationMeta(
    'quietEnd',
  );
  late final GeneratedColumn<int> quietEnd = GeneratedColumn<int>(
    'quiet_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 420',
    defaultValue: const CustomExpression('420'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    onboardingDone,
    themeMode,
    baselineMode,
    goals,
    workdays,
    arrivalMinute,
    quietStart,
    quietEnd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('onboarding_done')) {
      context.handle(
        _onboardingDoneMeta,
        onboardingDone.isAcceptableOrUnknown(
          data['onboarding_done']!,
          _onboardingDoneMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('baseline_mode')) {
      context.handle(
        _baselineModeMeta,
        baselineMode.isAcceptableOrUnknown(
          data['baseline_mode']!,
          _baselineModeMeta,
        ),
      );
    }
    if (data.containsKey('goals')) {
      context.handle(
        _goalsMeta,
        goals.isAcceptableOrUnknown(data['goals']!, _goalsMeta),
      );
    }
    if (data.containsKey('workdays')) {
      context.handle(
        _workdaysMeta,
        workdays.isAcceptableOrUnknown(data['workdays']!, _workdaysMeta),
      );
    }
    if (data.containsKey('arrival_minute')) {
      context.handle(
        _arrivalMinuteMeta,
        arrivalMinute.isAcceptableOrUnknown(
          data['arrival_minute']!,
          _arrivalMinuteMeta,
        ),
      );
    }
    if (data.containsKey('quiet_start')) {
      context.handle(
        _quietStartMeta,
        quietStart.isAcceptableOrUnknown(data['quiet_start']!, _quietStartMeta),
      );
    }
    if (data.containsKey('quiet_end')) {
      context.handle(
        _quietEndMeta,
        quietEnd.isAcceptableOrUnknown(data['quiet_end']!, _quietEndMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      onboardingDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_done'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      baselineMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baseline_mode'],
      )!,
      goals: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goals'],
      )!,
      workdays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workdays'],
      )!,
      arrivalMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}arrival_minute'],
      )!,
      quietStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_start'],
      )!,
      quietEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_end'],
      )!,
    );
  }

  @override
  Preferences createAlias(String alias) {
    return Preferences(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Preference extends DataClass implements Insertable<Preference> {
  final int id;
  final bool onboardingDone;
  final String themeMode;
  final String baselineMode;
  final String goals;
  final String workdays;
  final int arrivalMinute;
  final int quietStart;
  final int quietEnd;
  const Preference({
    required this.id,
    required this.onboardingDone,
    required this.themeMode,
    required this.baselineMode,
    required this.goals,
    required this.workdays,
    required this.arrivalMinute,
    required this.quietStart,
    required this.quietEnd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['onboarding_done'] = Variable<bool>(onboardingDone);
    map['theme_mode'] = Variable<String>(themeMode);
    map['baseline_mode'] = Variable<String>(baselineMode);
    map['goals'] = Variable<String>(goals);
    map['workdays'] = Variable<String>(workdays);
    map['arrival_minute'] = Variable<int>(arrivalMinute);
    map['quiet_start'] = Variable<int>(quietStart);
    map['quiet_end'] = Variable<int>(quietEnd);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      id: Value(id),
      onboardingDone: Value(onboardingDone),
      themeMode: Value(themeMode),
      baselineMode: Value(baselineMode),
      goals: Value(goals),
      workdays: Value(workdays),
      arrivalMinute: Value(arrivalMinute),
      quietStart: Value(quietStart),
      quietEnd: Value(quietEnd),
    );
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      id: serializer.fromJson<int>(json['id']),
      onboardingDone: serializer.fromJson<bool>(json['onboarding_done']),
      themeMode: serializer.fromJson<String>(json['theme_mode']),
      baselineMode: serializer.fromJson<String>(json['baseline_mode']),
      goals: serializer.fromJson<String>(json['goals']),
      workdays: serializer.fromJson<String>(json['workdays']),
      arrivalMinute: serializer.fromJson<int>(json['arrival_minute']),
      quietStart: serializer.fromJson<int>(json['quiet_start']),
      quietEnd: serializer.fromJson<int>(json['quiet_end']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'onboarding_done': serializer.toJson<bool>(onboardingDone),
      'theme_mode': serializer.toJson<String>(themeMode),
      'baseline_mode': serializer.toJson<String>(baselineMode),
      'goals': serializer.toJson<String>(goals),
      'workdays': serializer.toJson<String>(workdays),
      'arrival_minute': serializer.toJson<int>(arrivalMinute),
      'quiet_start': serializer.toJson<int>(quietStart),
      'quiet_end': serializer.toJson<int>(quietEnd),
    };
  }

  Preference copyWith({
    int? id,
    bool? onboardingDone,
    String? themeMode,
    String? baselineMode,
    String? goals,
    String? workdays,
    int? arrivalMinute,
    int? quietStart,
    int? quietEnd,
  }) => Preference(
    id: id ?? this.id,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    themeMode: themeMode ?? this.themeMode,
    baselineMode: baselineMode ?? this.baselineMode,
    goals: goals ?? this.goals,
    workdays: workdays ?? this.workdays,
    arrivalMinute: arrivalMinute ?? this.arrivalMinute,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
  );
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      id: data.id.present ? data.id.value : this.id,
      onboardingDone: data.onboardingDone.present
          ? data.onboardingDone.value
          : this.onboardingDone,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      baselineMode: data.baselineMode.present
          ? data.baselineMode.value
          : this.baselineMode,
      goals: data.goals.present ? data.goals.value : this.goals,
      workdays: data.workdays.present ? data.workdays.value : this.workdays,
      arrivalMinute: data.arrivalMinute.present
          ? data.arrivalMinute.value
          : this.arrivalMinute,
      quietStart: data.quietStart.present
          ? data.quietStart.value
          : this.quietStart,
      quietEnd: data.quietEnd.present ? data.quietEnd.value : this.quietEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('id: $id, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('themeMode: $themeMode, ')
          ..write('baselineMode: $baselineMode, ')
          ..write('goals: $goals, ')
          ..write('workdays: $workdays, ')
          ..write('arrivalMinute: $arrivalMinute, ')
          ..write('quietStart: $quietStart, ')
          ..write('quietEnd: $quietEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    onboardingDone,
    themeMode,
    baselineMode,
    goals,
    workdays,
    arrivalMinute,
    quietStart,
    quietEnd,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.id == this.id &&
          other.onboardingDone == this.onboardingDone &&
          other.themeMode == this.themeMode &&
          other.baselineMode == this.baselineMode &&
          other.goals == this.goals &&
          other.workdays == this.workdays &&
          other.arrivalMinute == this.arrivalMinute &&
          other.quietStart == this.quietStart &&
          other.quietEnd == this.quietEnd);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<int> id;
  final Value<bool> onboardingDone;
  final Value<String> themeMode;
  final Value<String> baselineMode;
  final Value<String> goals;
  final Value<String> workdays;
  final Value<int> arrivalMinute;
  final Value<int> quietStart;
  final Value<int> quietEnd;
  const PreferencesCompanion({
    this.id = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.baselineMode = const Value.absent(),
    this.goals = const Value.absent(),
    this.workdays = const Value.absent(),
    this.arrivalMinute = const Value.absent(),
    this.quietStart = const Value.absent(),
    this.quietEnd = const Value.absent(),
  });
  PreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.baselineMode = const Value.absent(),
    this.goals = const Value.absent(),
    this.workdays = const Value.absent(),
    this.arrivalMinute = const Value.absent(),
    this.quietStart = const Value.absent(),
    this.quietEnd = const Value.absent(),
  });
  static Insertable<Preference> custom({
    Expression<int>? id,
    Expression<bool>? onboardingDone,
    Expression<String>? themeMode,
    Expression<String>? baselineMode,
    Expression<String>? goals,
    Expression<String>? workdays,
    Expression<int>? arrivalMinute,
    Expression<int>? quietStart,
    Expression<int>? quietEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (onboardingDone != null) 'onboarding_done': onboardingDone,
      if (themeMode != null) 'theme_mode': themeMode,
      if (baselineMode != null) 'baseline_mode': baselineMode,
      if (goals != null) 'goals': goals,
      if (workdays != null) 'workdays': workdays,
      if (arrivalMinute != null) 'arrival_minute': arrivalMinute,
      if (quietStart != null) 'quiet_start': quietStart,
      if (quietEnd != null) 'quiet_end': quietEnd,
    });
  }

  PreferencesCompanion copyWith({
    Value<int>? id,
    Value<bool>? onboardingDone,
    Value<String>? themeMode,
    Value<String>? baselineMode,
    Value<String>? goals,
    Value<String>? workdays,
    Value<int>? arrivalMinute,
    Value<int>? quietStart,
    Value<int>? quietEnd,
  }) {
    return PreferencesCompanion(
      id: id ?? this.id,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      themeMode: themeMode ?? this.themeMode,
      baselineMode: baselineMode ?? this.baselineMode,
      goals: goals ?? this.goals,
      workdays: workdays ?? this.workdays,
      arrivalMinute: arrivalMinute ?? this.arrivalMinute,
      quietStart: quietStart ?? this.quietStart,
      quietEnd: quietEnd ?? this.quietEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (onboardingDone.present) {
      map['onboarding_done'] = Variable<bool>(onboardingDone.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (baselineMode.present) {
      map['baseline_mode'] = Variable<String>(baselineMode.value);
    }
    if (goals.present) {
      map['goals'] = Variable<String>(goals.value);
    }
    if (workdays.present) {
      map['workdays'] = Variable<String>(workdays.value);
    }
    if (arrivalMinute.present) {
      map['arrival_minute'] = Variable<int>(arrivalMinute.value);
    }
    if (quietStart.present) {
      map['quiet_start'] = Variable<int>(quietStart.value);
    }
    if (quietEnd.present) {
      map['quiet_end'] = Variable<int>(quietEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('id: $id, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('themeMode: $themeMode, ')
          ..write('baselineMode: $baselineMode, ')
          ..write('goals: $goals, ')
          ..write('workdays: $workdays, ')
          ..write('arrivalMinute: $arrivalMinute, ')
          ..write('quietStart: $quietStart, ')
          ..write('quietEnd: $quietEnd')
          ..write(')'))
        .toString();
  }
}

class Tasks extends Table with TableInfo<Tasks, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tasks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES categories(id)',
  );
  static const VerificationMeta _draftJsonMeta = const VerificationMeta(
    'draftJson',
  );
  late final GeneratedColumn<String> draftJson = GeneratedColumn<String>(
    'draft_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    draftJson,
    effectiveFrom,
    archivedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('draft_json')) {
      context.handle(
        _draftJsonMeta,
        draftJson.isAcceptableOrUnknown(data['draft_json']!, _draftJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_draftJsonMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      draftJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_json'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Tasks createAlias(String alias) {
    return Tasks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final String categoryId;
  final String draftJson;
  final String? effectiveFrom;
  final int? archivedAt;
  final int createdAt;
  final int updatedAt;
  const Task({
    required this.id,
    required this.categoryId,
    required this.draftJson,
    this.effectiveFrom,
    this.archivedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['draft_json'] = Variable<String>(draftJson);
    if (!nullToAbsent || effectiveFrom != null) {
      map['effective_from'] = Variable<String>(effectiveFrom);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      draftJson: Value(draftJson),
      effectiveFrom: effectiveFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveFrom),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['category_id']),
      draftJson: serializer.fromJson<String>(json['draft_json']),
      effectiveFrom: serializer.fromJson<String?>(json['effective_from']),
      archivedAt: serializer.fromJson<int?>(json['archived_at']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category_id': serializer.toJson<String>(categoryId),
      'draft_json': serializer.toJson<String>(draftJson),
      'effective_from': serializer.toJson<String?>(effectiveFrom),
      'archived_at': serializer.toJson<int?>(archivedAt),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Task copyWith({
    String? id,
    String? categoryId,
    String? draftJson,
    Value<String?> effectiveFrom = const Value.absent(),
    Value<int?> archivedAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Task(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    draftJson: draftJson ?? this.draftJson,
    effectiveFrom: effectiveFrom.present
        ? effectiveFrom.value
        : this.effectiveFrom,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      draftJson: data.draftJson.present ? data.draftJson.value : this.draftJson,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('draftJson: $draftJson, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    draftJson,
    effectiveFrom,
    archivedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.draftJson == this.draftJson &&
          other.effectiveFrom == this.effectiveFrom &&
          other.archivedAt == this.archivedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<String> draftJson;
  final Value<String?> effectiveFrom;
  final Value<int?> archivedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.draftJson = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String categoryId,
    required String draftJson,
    this.effectiveFrom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       categoryId = Value(categoryId),
       draftJson = Value(draftJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<String>? draftJson,
    Expression<String>? effectiveFrom,
    Expression<int>? archivedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (draftJson != null) 'draft_json': draftJson,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? categoryId,
    Value<String>? draftJson,
    Value<String?>? effectiveFrom,
    Value<int?>? archivedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      draftJson: draftJson ?? this.draftJson,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      archivedAt: archivedAt ?? this.archivedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (draftJson.present) {
      map['draft_json'] = Variable<String>(draftJson.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('draftJson: $draftJson, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Occurrences extends Table with TableInfo<Occurrences, Occurrence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Occurrences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tasks(id)',
  );
  static const VerificationMeta _recurrenceKeyMeta = const VerificationMeta(
    'recurrenceKey',
  );
  late final GeneratedColumn<String> recurrenceKey = GeneratedColumn<String>(
    'recurrence_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _originalDateMeta = const VerificationMeta(
    'originalDate',
  );
  late final GeneratedColumn<String> originalDate = GeneratedColumn<String>(
    'original_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _originalDueAtMeta = const VerificationMeta(
    'originalDueAt',
  );
  late final GeneratedColumn<int> originalDueAt = GeneratedColumn<int>(
    'original_due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _zoneIdMeta = const VerificationMeta('zoneId');
  late final GeneratedColumn<String> zoneId = GeneratedColumn<String>(
    'zone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _completedStepsMeta = const VerificationMeta(
    'completedSteps',
  );
  late final GeneratedColumn<String> completedSteps = GeneratedColumn<String>(
    'completed_steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'[]\'',
    defaultValue: const CustomExpression('\'[]\''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'pending\' CHECK (status IN (\'pending\', \'inProgress\', \'completed\', \'skipped\'))',
    defaultValue: const CustomExpression('\'pending\''),
  );
  static const VerificationMeta _isExceptionMeta = const VerificationMeta(
    'isException',
  );
  late final GeneratedColumn<bool> isException = GeneratedColumn<bool>(
    'is_exception',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT FALSE',
    defaultValue: const CustomExpression('FALSE'),
  );
  static const VerificationMeta _firstStartedAtMeta = const VerificationMeta(
    'firstStartedAt',
  );
  late final GeneratedColumn<int> firstStartedAt = GeneratedColumn<int>(
    'first_started_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _skippedAtMeta = const VerificationMeta(
    'skippedAt',
  );
  late final GeneratedColumn<int> skippedAt = GeneratedColumn<int>(
    'skipped_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskId,
    recurrenceKey,
    originalDate,
    originalDueAt,
    localDate,
    dueAt,
    zoneId,
    snapshot,
    completedSteps,
    status,
    isException,
    firstStartedAt,
    completedAt,
    skippedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'occurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Occurrence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('recurrence_key')) {
      context.handle(
        _recurrenceKeyMeta,
        recurrenceKey.isAcceptableOrUnknown(
          data['recurrence_key']!,
          _recurrenceKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceKeyMeta);
    }
    if (data.containsKey('original_date')) {
      context.handle(
        _originalDateMeta,
        originalDate.isAcceptableOrUnknown(
          data['original_date']!,
          _originalDateMeta,
        ),
      );
    }
    if (data.containsKey('original_due_at')) {
      context.handle(
        _originalDueAtMeta,
        originalDueAt.isAcceptableOrUnknown(
          data['original_due_at']!,
          _originalDueAtMeta,
        ),
      );
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('zone_id')) {
      context.handle(
        _zoneIdMeta,
        zoneId.isAcceptableOrUnknown(data['zone_id']!, _zoneIdMeta),
      );
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotMeta);
    }
    if (data.containsKey('completed_steps')) {
      context.handle(
        _completedStepsMeta,
        completedSteps.isAcceptableOrUnknown(
          data['completed_steps']!,
          _completedStepsMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_exception')) {
      context.handle(
        _isExceptionMeta,
        isException.isAcceptableOrUnknown(
          data['is_exception']!,
          _isExceptionMeta,
        ),
      );
    }
    if (data.containsKey('first_started_at')) {
      context.handle(
        _firstStartedAtMeta,
        firstStartedAt.isAcceptableOrUnknown(
          data['first_started_at']!,
          _firstStartedAtMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('skipped_at')) {
      context.handle(
        _skippedAtMeta,
        skippedAt.isAcceptableOrUnknown(data['skipped_at']!, _skippedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {taskId, recurrenceKey},
  ];
  @override
  Occurrence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Occurrence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      recurrenceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_key'],
      )!,
      originalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_date'],
      ),
      originalDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_due_at'],
      ),
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_at'],
      ),
      zoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone_id'],
      ),
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      )!,
      completedSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_steps'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      isException: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_exception'],
      )!,
      firstStartedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      skippedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skipped_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Occurrences createAlias(String alias) {
    return Occurrences(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(task_id, recurrence_key)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Occurrence extends DataClass implements Insertable<Occurrence> {
  final String id;
  final String taskId;
  final String recurrenceKey;
  final String? originalDate;
  final int? originalDueAt;
  final String? localDate;
  final int? dueAt;
  final String? zoneId;
  final String snapshot;
  final String completedSteps;
  final String status;
  final bool isException;
  final int? firstStartedAt;
  final int? completedAt;
  final int? skippedAt;
  final int createdAt;
  final int updatedAt;
  const Occurrence({
    required this.id,
    required this.taskId,
    required this.recurrenceKey,
    this.originalDate,
    this.originalDueAt,
    this.localDate,
    this.dueAt,
    this.zoneId,
    required this.snapshot,
    required this.completedSteps,
    required this.status,
    required this.isException,
    this.firstStartedAt,
    this.completedAt,
    this.skippedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['recurrence_key'] = Variable<String>(recurrenceKey);
    if (!nullToAbsent || originalDate != null) {
      map['original_date'] = Variable<String>(originalDate);
    }
    if (!nullToAbsent || originalDueAt != null) {
      map['original_due_at'] = Variable<int>(originalDueAt);
    }
    if (!nullToAbsent || localDate != null) {
      map['local_date'] = Variable<String>(localDate);
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>(dueAt);
    }
    if (!nullToAbsent || zoneId != null) {
      map['zone_id'] = Variable<String>(zoneId);
    }
    map['snapshot'] = Variable<String>(snapshot);
    map['completed_steps'] = Variable<String>(completedSteps);
    map['status'] = Variable<String>(status);
    map['is_exception'] = Variable<bool>(isException);
    if (!nullToAbsent || firstStartedAt != null) {
      map['first_started_at'] = Variable<int>(firstStartedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    if (!nullToAbsent || skippedAt != null) {
      map['skipped_at'] = Variable<int>(skippedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  OccurrencesCompanion toCompanion(bool nullToAbsent) {
    return OccurrencesCompanion(
      id: Value(id),
      taskId: Value(taskId),
      recurrenceKey: Value(recurrenceKey),
      originalDate: originalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(originalDate),
      originalDueAt: originalDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(originalDueAt),
      localDate: localDate == null && nullToAbsent
          ? const Value.absent()
          : Value(localDate),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      zoneId: zoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(zoneId),
      snapshot: Value(snapshot),
      completedSteps: Value(completedSteps),
      status: Value(status),
      isException: Value(isException),
      firstStartedAt: firstStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstStartedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      skippedAt: skippedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(skippedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Occurrence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Occurrence(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['task_id']),
      recurrenceKey: serializer.fromJson<String>(json['recurrence_key']),
      originalDate: serializer.fromJson<String?>(json['original_date']),
      originalDueAt: serializer.fromJson<int?>(json['original_due_at']),
      localDate: serializer.fromJson<String?>(json['local_date']),
      dueAt: serializer.fromJson<int?>(json['due_at']),
      zoneId: serializer.fromJson<String?>(json['zone_id']),
      snapshot: serializer.fromJson<String>(json['snapshot']),
      completedSteps: serializer.fromJson<String>(json['completed_steps']),
      status: serializer.fromJson<String>(json['status']),
      isException: serializer.fromJson<bool>(json['is_exception']),
      firstStartedAt: serializer.fromJson<int?>(json['first_started_at']),
      completedAt: serializer.fromJson<int?>(json['completed_at']),
      skippedAt: serializer.fromJson<int?>(json['skipped_at']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'task_id': serializer.toJson<String>(taskId),
      'recurrence_key': serializer.toJson<String>(recurrenceKey),
      'original_date': serializer.toJson<String?>(originalDate),
      'original_due_at': serializer.toJson<int?>(originalDueAt),
      'local_date': serializer.toJson<String?>(localDate),
      'due_at': serializer.toJson<int?>(dueAt),
      'zone_id': serializer.toJson<String?>(zoneId),
      'snapshot': serializer.toJson<String>(snapshot),
      'completed_steps': serializer.toJson<String>(completedSteps),
      'status': serializer.toJson<String>(status),
      'is_exception': serializer.toJson<bool>(isException),
      'first_started_at': serializer.toJson<int?>(firstStartedAt),
      'completed_at': serializer.toJson<int?>(completedAt),
      'skipped_at': serializer.toJson<int?>(skippedAt),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Occurrence copyWith({
    String? id,
    String? taskId,
    String? recurrenceKey,
    Value<String?> originalDate = const Value.absent(),
    Value<int?> originalDueAt = const Value.absent(),
    Value<String?> localDate = const Value.absent(),
    Value<int?> dueAt = const Value.absent(),
    Value<String?> zoneId = const Value.absent(),
    String? snapshot,
    String? completedSteps,
    String? status,
    bool? isException,
    Value<int?> firstStartedAt = const Value.absent(),
    Value<int?> completedAt = const Value.absent(),
    Value<int?> skippedAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Occurrence(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    recurrenceKey: recurrenceKey ?? this.recurrenceKey,
    originalDate: originalDate.present ? originalDate.value : this.originalDate,
    originalDueAt: originalDueAt.present
        ? originalDueAt.value
        : this.originalDueAt,
    localDate: localDate.present ? localDate.value : this.localDate,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    zoneId: zoneId.present ? zoneId.value : this.zoneId,
    snapshot: snapshot ?? this.snapshot,
    completedSteps: completedSteps ?? this.completedSteps,
    status: status ?? this.status,
    isException: isException ?? this.isException,
    firstStartedAt: firstStartedAt.present
        ? firstStartedAt.value
        : this.firstStartedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    skippedAt: skippedAt.present ? skippedAt.value : this.skippedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Occurrence copyWithCompanion(OccurrencesCompanion data) {
    return Occurrence(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      recurrenceKey: data.recurrenceKey.present
          ? data.recurrenceKey.value
          : this.recurrenceKey,
      originalDate: data.originalDate.present
          ? data.originalDate.value
          : this.originalDate,
      originalDueAt: data.originalDueAt.present
          ? data.originalDueAt.value
          : this.originalDueAt,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      zoneId: data.zoneId.present ? data.zoneId.value : this.zoneId,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
      completedSteps: data.completedSteps.present
          ? data.completedSteps.value
          : this.completedSteps,
      status: data.status.present ? data.status.value : this.status,
      isException: data.isException.present
          ? data.isException.value
          : this.isException,
      firstStartedAt: data.firstStartedAt.present
          ? data.firstStartedAt.value
          : this.firstStartedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      skippedAt: data.skippedAt.present ? data.skippedAt.value : this.skippedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Occurrence(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('recurrenceKey: $recurrenceKey, ')
          ..write('originalDate: $originalDate, ')
          ..write('originalDueAt: $originalDueAt, ')
          ..write('localDate: $localDate, ')
          ..write('dueAt: $dueAt, ')
          ..write('zoneId: $zoneId, ')
          ..write('snapshot: $snapshot, ')
          ..write('completedSteps: $completedSteps, ')
          ..write('status: $status, ')
          ..write('isException: $isException, ')
          ..write('firstStartedAt: $firstStartedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skippedAt: $skippedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    taskId,
    recurrenceKey,
    originalDate,
    originalDueAt,
    localDate,
    dueAt,
    zoneId,
    snapshot,
    completedSteps,
    status,
    isException,
    firstStartedAt,
    completedAt,
    skippedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Occurrence &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.recurrenceKey == this.recurrenceKey &&
          other.originalDate == this.originalDate &&
          other.originalDueAt == this.originalDueAt &&
          other.localDate == this.localDate &&
          other.dueAt == this.dueAt &&
          other.zoneId == this.zoneId &&
          other.snapshot == this.snapshot &&
          other.completedSteps == this.completedSteps &&
          other.status == this.status &&
          other.isException == this.isException &&
          other.firstStartedAt == this.firstStartedAt &&
          other.completedAt == this.completedAt &&
          other.skippedAt == this.skippedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OccurrencesCompanion extends UpdateCompanion<Occurrence> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<String> recurrenceKey;
  final Value<String?> originalDate;
  final Value<int?> originalDueAt;
  final Value<String?> localDate;
  final Value<int?> dueAt;
  final Value<String?> zoneId;
  final Value<String> snapshot;
  final Value<String> completedSteps;
  final Value<String> status;
  final Value<bool> isException;
  final Value<int?> firstStartedAt;
  final Value<int?> completedAt;
  final Value<int?> skippedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const OccurrencesCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.recurrenceKey = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.originalDueAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.zoneId = const Value.absent(),
    this.snapshot = const Value.absent(),
    this.completedSteps = const Value.absent(),
    this.status = const Value.absent(),
    this.isException = const Value.absent(),
    this.firstStartedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.skippedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OccurrencesCompanion.insert({
    required String id,
    required String taskId,
    required String recurrenceKey,
    this.originalDate = const Value.absent(),
    this.originalDueAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.zoneId = const Value.absent(),
    required String snapshot,
    this.completedSteps = const Value.absent(),
    this.status = const Value.absent(),
    this.isException = const Value.absent(),
    this.firstStartedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.skippedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       taskId = Value(taskId),
       recurrenceKey = Value(recurrenceKey),
       snapshot = Value(snapshot),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Occurrence> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<String>? recurrenceKey,
    Expression<String>? originalDate,
    Expression<int>? originalDueAt,
    Expression<String>? localDate,
    Expression<int>? dueAt,
    Expression<String>? zoneId,
    Expression<String>? snapshot,
    Expression<String>? completedSteps,
    Expression<String>? status,
    Expression<bool>? isException,
    Expression<int>? firstStartedAt,
    Expression<int>? completedAt,
    Expression<int>? skippedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (recurrenceKey != null) 'recurrence_key': recurrenceKey,
      if (originalDate != null) 'original_date': originalDate,
      if (originalDueAt != null) 'original_due_at': originalDueAt,
      if (localDate != null) 'local_date': localDate,
      if (dueAt != null) 'due_at': dueAt,
      if (zoneId != null) 'zone_id': zoneId,
      if (snapshot != null) 'snapshot': snapshot,
      if (completedSteps != null) 'completed_steps': completedSteps,
      if (status != null) 'status': status,
      if (isException != null) 'is_exception': isException,
      if (firstStartedAt != null) 'first_started_at': firstStartedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (skippedAt != null) 'skipped_at': skippedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OccurrencesCompanion copyWith({
    Value<String>? id,
    Value<String>? taskId,
    Value<String>? recurrenceKey,
    Value<String?>? originalDate,
    Value<int?>? originalDueAt,
    Value<String?>? localDate,
    Value<int?>? dueAt,
    Value<String?>? zoneId,
    Value<String>? snapshot,
    Value<String>? completedSteps,
    Value<String>? status,
    Value<bool>? isException,
    Value<int?>? firstStartedAt,
    Value<int?>? completedAt,
    Value<int?>? skippedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return OccurrencesCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      recurrenceKey: recurrenceKey ?? this.recurrenceKey,
      originalDate: originalDate ?? this.originalDate,
      originalDueAt: originalDueAt ?? this.originalDueAt,
      localDate: localDate ?? this.localDate,
      dueAt: dueAt ?? this.dueAt,
      zoneId: zoneId ?? this.zoneId,
      snapshot: snapshot ?? this.snapshot,
      completedSteps: completedSteps ?? this.completedSteps,
      status: status ?? this.status,
      isException: isException ?? this.isException,
      firstStartedAt: firstStartedAt ?? this.firstStartedAt,
      completedAt: completedAt ?? this.completedAt,
      skippedAt: skippedAt ?? this.skippedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (recurrenceKey.present) {
      map['recurrence_key'] = Variable<String>(recurrenceKey.value);
    }
    if (originalDate.present) {
      map['original_date'] = Variable<String>(originalDate.value);
    }
    if (originalDueAt.present) {
      map['original_due_at'] = Variable<int>(originalDueAt.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (zoneId.present) {
      map['zone_id'] = Variable<String>(zoneId.value);
    }
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    if (completedSteps.present) {
      map['completed_steps'] = Variable<String>(completedSteps.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isException.present) {
      map['is_exception'] = Variable<bool>(isException.value);
    }
    if (firstStartedAt.present) {
      map['first_started_at'] = Variable<int>(firstStartedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (skippedAt.present) {
      map['skipped_at'] = Variable<int>(skippedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OccurrencesCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('recurrenceKey: $recurrenceKey, ')
          ..write('originalDate: $originalDate, ')
          ..write('originalDueAt: $originalDueAt, ')
          ..write('localDate: $localDate, ')
          ..write('dueAt: $dueAt, ')
          ..write('zoneId: $zoneId, ')
          ..write('snapshot: $snapshot, ')
          ..write('completedSteps: $completedSteps, ')
          ..write('status: $status, ')
          ..write('isException: $isException, ')
          ..write('firstStartedAt: $firstStartedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skippedAt: $skippedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class NotificationJobs extends Table
    with TableInfo<NotificationJobs, NotificationJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  NotificationJobs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _platformIdMeta = const VerificationMeta(
    'platformId',
  );
  late final GeneratedColumn<int> platformId = GeneratedColumn<int>(
    'platform_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL UNIQUE REFERENCES occurrences(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _snoozeAtMeta = const VerificationMeta(
    'snoozeAt',
  );
  late final GeneratedColumn<int> snoozeAt = GeneratedColumn<int>(
    'snooze_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [platformId, occurrenceId, snoozeAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('platform_id')) {
      context.handle(
        _platformIdMeta,
        platformId.isAcceptableOrUnknown(data['platform_id']!, _platformIdMeta),
      );
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('snooze_at')) {
      context.handle(
        _snoozeAtMeta,
        snoozeAt.isAcceptableOrUnknown(data['snooze_at']!, _snoozeAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {platformId};
  @override
  NotificationJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationJob(
      platformId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}platform_id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      snoozeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snooze_at'],
      ),
    );
  }

  @override
  NotificationJobs createAlias(String alias) {
    return NotificationJobs(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class NotificationJob extends DataClass implements Insertable<NotificationJob> {
  final int platformId;
  final String occurrenceId;
  final int? snoozeAt;
  const NotificationJob({
    required this.platformId,
    required this.occurrenceId,
    this.snoozeAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['platform_id'] = Variable<int>(platformId);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    if (!nullToAbsent || snoozeAt != null) {
      map['snooze_at'] = Variable<int>(snoozeAt);
    }
    return map;
  }

  NotificationJobsCompanion toCompanion(bool nullToAbsent) {
    return NotificationJobsCompanion(
      platformId: Value(platformId),
      occurrenceId: Value(occurrenceId),
      snoozeAt: snoozeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeAt),
    );
  }

  factory NotificationJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationJob(
      platformId: serializer.fromJson<int>(json['platform_id']),
      occurrenceId: serializer.fromJson<String>(json['occurrence_id']),
      snoozeAt: serializer.fromJson<int?>(json['snooze_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'platform_id': serializer.toJson<int>(platformId),
      'occurrence_id': serializer.toJson<String>(occurrenceId),
      'snooze_at': serializer.toJson<int?>(snoozeAt),
    };
  }

  NotificationJob copyWith({
    int? platformId,
    String? occurrenceId,
    Value<int?> snoozeAt = const Value.absent(),
  }) => NotificationJob(
    platformId: platformId ?? this.platformId,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    snoozeAt: snoozeAt.present ? snoozeAt.value : this.snoozeAt,
  );
  NotificationJob copyWithCompanion(NotificationJobsCompanion data) {
    return NotificationJob(
      platformId: data.platformId.present
          ? data.platformId.value
          : this.platformId,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      snoozeAt: data.snoozeAt.present ? data.snoozeAt.value : this.snoozeAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationJob(')
          ..write('platformId: $platformId, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('snoozeAt: $snoozeAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(platformId, occurrenceId, snoozeAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationJob &&
          other.platformId == this.platformId &&
          other.occurrenceId == this.occurrenceId &&
          other.snoozeAt == this.snoozeAt);
}

class NotificationJobsCompanion extends UpdateCompanion<NotificationJob> {
  final Value<int> platformId;
  final Value<String> occurrenceId;
  final Value<int?> snoozeAt;
  const NotificationJobsCompanion({
    this.platformId = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.snoozeAt = const Value.absent(),
  });
  NotificationJobsCompanion.insert({
    this.platformId = const Value.absent(),
    required String occurrenceId,
    this.snoozeAt = const Value.absent(),
  }) : occurrenceId = Value(occurrenceId);
  static Insertable<NotificationJob> custom({
    Expression<int>? platformId,
    Expression<String>? occurrenceId,
    Expression<int>? snoozeAt,
  }) {
    return RawValuesInsertable({
      if (platformId != null) 'platform_id': platformId,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (snoozeAt != null) 'snooze_at': snoozeAt,
    });
  }

  NotificationJobsCompanion copyWith({
    Value<int>? platformId,
    Value<String>? occurrenceId,
    Value<int?>? snoozeAt,
  }) {
    return NotificationJobsCompanion(
      platformId: platformId ?? this.platformId,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      snoozeAt: snoozeAt ?? this.snoozeAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (platformId.present) {
      map['platform_id'] = Variable<int>(platformId.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (snoozeAt.present) {
      map['snooze_at'] = Variable<int>(snoozeAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationJobsCompanion(')
          ..write('platformId: $platformId, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('snoozeAt: $snoozeAt')
          ..write(')'))
        .toString();
  }
}

class TaskEvents extends Table with TableInfo<TaskEvents, TaskEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TaskEvents(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES occurrences(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _atUtcMeta = const VerificationMeta('atUtc');
  late final GeneratedColumn<int> atUtc = GeneratedColumn<int>(
    'at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurrenceId,
    kind,
    atUtc,
    commandId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('at_utc')) {
      context.handle(
        _atUtcMeta,
        atUtc.isAcceptableOrUnknown(data['at_utc']!, _atUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_atUtcMeta);
    }
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      atUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_utc'],
      )!,
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      ),
    );
  }

  @override
  TaskEvents createAlias(String alias) {
    return TaskEvents(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TaskEvent extends DataClass implements Insertable<TaskEvent> {
  final String id;
  final String occurrenceId;
  final String kind;
  final int atUtc;
  final String? commandId;
  const TaskEvent({
    required this.id,
    required this.occurrenceId,
    required this.kind,
    required this.atUtc,
    this.commandId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['kind'] = Variable<String>(kind);
    map['at_utc'] = Variable<int>(atUtc);
    if (!nullToAbsent || commandId != null) {
      map['command_id'] = Variable<String>(commandId);
    }
    return map;
  }

  TaskEventsCompanion toCompanion(bool nullToAbsent) {
    return TaskEventsCompanion(
      id: Value(id),
      occurrenceId: Value(occurrenceId),
      kind: Value(kind),
      atUtc: Value(atUtc),
      commandId: commandId == null && nullToAbsent
          ? const Value.absent()
          : Value(commandId),
    );
  }

  factory TaskEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskEvent(
      id: serializer.fromJson<String>(json['id']),
      occurrenceId: serializer.fromJson<String>(json['occurrence_id']),
      kind: serializer.fromJson<String>(json['kind']),
      atUtc: serializer.fromJson<int>(json['at_utc']),
      commandId: serializer.fromJson<String?>(json['command_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurrence_id': serializer.toJson<String>(occurrenceId),
      'kind': serializer.toJson<String>(kind),
      'at_utc': serializer.toJson<int>(atUtc),
      'command_id': serializer.toJson<String?>(commandId),
    };
  }

  TaskEvent copyWith({
    String? id,
    String? occurrenceId,
    String? kind,
    int? atUtc,
    Value<String?> commandId = const Value.absent(),
  }) => TaskEvent(
    id: id ?? this.id,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    kind: kind ?? this.kind,
    atUtc: atUtc ?? this.atUtc,
    commandId: commandId.present ? commandId.value : this.commandId,
  );
  TaskEvent copyWithCompanion(TaskEventsCompanion data) {
    return TaskEvent(
      id: data.id.present ? data.id.value : this.id,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      atUtc: data.atUtc.present ? data.atUtc.value : this.atUtc,
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskEvent(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('kind: $kind, ')
          ..write('atUtc: $atUtc, ')
          ..write('commandId: $commandId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, occurrenceId, kind, atUtc, commandId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskEvent &&
          other.id == this.id &&
          other.occurrenceId == this.occurrenceId &&
          other.kind == this.kind &&
          other.atUtc == this.atUtc &&
          other.commandId == this.commandId);
}

class TaskEventsCompanion extends UpdateCompanion<TaskEvent> {
  final Value<String> id;
  final Value<String> occurrenceId;
  final Value<String> kind;
  final Value<int> atUtc;
  final Value<String?> commandId;
  final Value<int> rowid;
  const TaskEventsCompanion({
    this.id = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.atUtc = const Value.absent(),
    this.commandId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskEventsCompanion.insert({
    required String id,
    required String occurrenceId,
    required String kind,
    required int atUtc,
    this.commandId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurrenceId = Value(occurrenceId),
       kind = Value(kind),
       atUtc = Value(atUtc);
  static Insertable<TaskEvent> custom({
    Expression<String>? id,
    Expression<String>? occurrenceId,
    Expression<String>? kind,
    Expression<int>? atUtc,
    Expression<String>? commandId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (kind != null) 'kind': kind,
      if (atUtc != null) 'at_utc': atUtc,
      if (commandId != null) 'command_id': commandId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? occurrenceId,
    Value<String>? kind,
    Value<int>? atUtc,
    Value<String?>? commandId,
    Value<int>? rowid,
  }) {
    return TaskEventsCompanion(
      id: id ?? this.id,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      kind: kind ?? this.kind,
      atUtc: atUtc ?? this.atUtc,
      commandId: commandId ?? this.commandId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (atUtc.present) {
      map['at_utc'] = Variable<int>(atUtc.value);
    }
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskEventsCompanion(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('kind: $kind, ')
          ..write('atUtc: $atUtc, ')
          ..write('commandId: $commandId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class EffectJobs extends Table with TableInfo<EffectJobs, EffectJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EffectJobs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _requestedRevisionMeta = const VerificationMeta(
    'requestedRevision',
  );
  late final GeneratedColumn<int> requestedRevision = GeneratedColumn<int>(
    'requested_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [kind, requestedRevision];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'effect_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<EffectJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('requested_revision')) {
      context.handle(
        _requestedRevisionMeta,
        requestedRevision.isAcceptableOrUnknown(
          data['requested_revision']!,
          _requestedRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedRevisionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind};
  @override
  EffectJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EffectJob(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      requestedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}requested_revision'],
      )!,
    );
  }

  @override
  EffectJobs createAlias(String alias) {
    return EffectJobs(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class EffectJob extends DataClass implements Insertable<EffectJob> {
  final String kind;
  final int requestedRevision;
  const EffectJob({required this.kind, required this.requestedRevision});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['requested_revision'] = Variable<int>(requestedRevision);
    return map;
  }

  EffectJobsCompanion toCompanion(bool nullToAbsent) {
    return EffectJobsCompanion(
      kind: Value(kind),
      requestedRevision: Value(requestedRevision),
    );
  }

  factory EffectJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EffectJob(
      kind: serializer.fromJson<String>(json['kind']),
      requestedRevision: serializer.fromJson<int>(json['requested_revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'requested_revision': serializer.toJson<int>(requestedRevision),
    };
  }

  EffectJob copyWith({String? kind, int? requestedRevision}) => EffectJob(
    kind: kind ?? this.kind,
    requestedRevision: requestedRevision ?? this.requestedRevision,
  );
  EffectJob copyWithCompanion(EffectJobsCompanion data) {
    return EffectJob(
      kind: data.kind.present ? data.kind.value : this.kind,
      requestedRevision: data.requestedRevision.present
          ? data.requestedRevision.value
          : this.requestedRevision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EffectJob(')
          ..write('kind: $kind, ')
          ..write('requestedRevision: $requestedRevision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, requestedRevision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EffectJob &&
          other.kind == this.kind &&
          other.requestedRevision == this.requestedRevision);
}

class EffectJobsCompanion extends UpdateCompanion<EffectJob> {
  final Value<String> kind;
  final Value<int> requestedRevision;
  final Value<int> rowid;
  const EffectJobsCompanion({
    this.kind = const Value.absent(),
    this.requestedRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EffectJobsCompanion.insert({
    required String kind,
    required int requestedRevision,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       requestedRevision = Value(requestedRevision);
  static Insertable<EffectJob> custom({
    Expression<String>? kind,
    Expression<int>? requestedRevision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (requestedRevision != null) 'requested_revision': requestedRevision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EffectJobsCompanion copyWith({
    Value<String>? kind,
    Value<int>? requestedRevision,
    Value<int>? rowid,
  }) {
    return EffectJobsCompanion(
      kind: kind ?? this.kind,
      requestedRevision: requestedRevision ?? this.requestedRevision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (requestedRevision.present) {
      map['requested_revision'] = Variable<int>(requestedRevision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EffectJobsCompanion(')
          ..write('kind: $kind, ')
          ..write('requestedRevision: $requestedRevision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Categories categories = Categories(this);
  late final Preferences preferences = Preferences(this);
  late final Tasks tasks = Tasks(this);
  late final Occurrences occurrences = Occurrences(this);
  late final Index occurrencesCalendar = Index(
    'occurrences_calendar',
    'CREATE INDEX occurrences_calendar ON occurrences (local_date, status, due_at)',
  );
  late final NotificationJobs notificationJobs = NotificationJobs(this);
  late final TaskEvents taskEvents = TaskEvents(this);
  late final Index eventsOccurrence = Index(
    'events_occurrence',
    'CREATE INDEX events_occurrence ON task_events (occurrence_id, at_utc)',
  );
  late final EffectJobs effectJobs = EffectJobs(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    preferences,
    tasks,
    occurrences,
    occurrencesCalendar,
    notificationJobs,
    taskEvents,
    eventsOccurrence,
    effectJobs,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'occurrences',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notification_jobs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'occurrences',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('task_events', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $CategoriesCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  Value<int> rowid,
});
typedef $CategoriesUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> rowid,
});

final class $CategoriesReferences
    extends BaseReferences<_$AppDatabase, Categories, Category> {
  $CategoriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Tasks, List<Task>> _tasksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tasks,
    aliasName: 'categories__id__tasks__category_id',
  );

  $TasksProcessedTableManager get tasksRefs {
    final manager = $TasksTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CategoriesFilterComposer extends Composer<_$AppDatabase, Categories> {
  $CategoriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tasksRefs(
    Expression<bool> Function($TasksFilterComposer f) f,
  ) {
    final $TasksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TasksFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CategoriesOrderingComposer extends Composer<_$AppDatabase, Categories> {
  $CategoriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CategoriesAnnotationComposer
    extends Composer<_$AppDatabase, Categories> {
  $CategoriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> tasksRefs<T extends Object>(
    Expression<T> Function($TasksAnnotationComposer a) f,
  ) {
    final $TasksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TasksAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CategoriesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Categories,
          Category,
          $CategoriesFilterComposer,
          $CategoriesOrderingComposer,
          $CategoriesAnnotationComposer,
          $CategoriesCreateCompanionBuilder,
          $CategoriesUpdateCompanionBuilder,
          (Category, $CategoriesReferences),
          Category,
          PrefetchHooks Function({bool tasksRefs})
        > {
  $CategoriesTableManager(_$AppDatabase db, Categories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CategoriesCompanion(id: id, name: name, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<int> rowid = const Value.absent(),
          }) => CategoriesCompanion.insert(id: id, name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Categories, Category>(table),
                  $CategoriesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tasksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tasksRefs) db.tasks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tasksRefs)
                    await $_getPrefetchedDataByColumns<
                      Category,
                      Categories,
                      Task,
                      Tasks
                    >(
                      currentTable: table,
                      referencedTable: $CategoriesReferences._tasksRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $CategoriesReferences(db, table, p0).tasksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $CategoriesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Categories,
      Category,
      $CategoriesFilterComposer,
      $CategoriesOrderingComposer,
      $CategoriesAnnotationComposer,
      $CategoriesCreateCompanionBuilder,
      $CategoriesUpdateCompanionBuilder,
      (Category, $CategoriesReferences),
      Category,
      PrefetchHooks Function({bool tasksRefs})
    >;
typedef $PreferencesCreateCompanionBuilder = PreferencesCompanion Function({
  Value<int> id,
  Value<bool> onboardingDone,
  Value<String> themeMode,
  Value<String> baselineMode,
  Value<String> goals,
  Value<String> workdays,
  Value<int> arrivalMinute,
  Value<int> quietStart,
  Value<int> quietEnd,
});
typedef $PreferencesUpdateCompanionBuilder = PreferencesCompanion Function({
  Value<int> id,
  Value<bool> onboardingDone,
  Value<String> themeMode,
  Value<String> baselineMode,
  Value<String> goals,
  Value<String> workdays,
  Value<int> arrivalMinute,
  Value<int> quietStart,
  Value<int> quietEnd,
});

class $PreferencesFilterComposer extends Composer<_$AppDatabase, Preferences> {
  $PreferencesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baselineMode => $composableBuilder(
    column: $table.baselineMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goals => $composableBuilder(
    column: $table.goals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workdays => $composableBuilder(
    column: $table.workdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get arrivalMinute => $composableBuilder(
    column: $table.arrivalMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietStart => $composableBuilder(
    column: $table.quietStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietEnd => $composableBuilder(
    column: $table.quietEnd,
    builder: (column) => ColumnFilters(column),
  );
}

class $PreferencesOrderingComposer
    extends Composer<_$AppDatabase, Preferences> {
  $PreferencesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baselineMode => $composableBuilder(
    column: $table.baselineMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goals => $composableBuilder(
    column: $table.goals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workdays => $composableBuilder(
    column: $table.workdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get arrivalMinute => $composableBuilder(
    column: $table.arrivalMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietStart => $composableBuilder(
    column: $table.quietStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietEnd => $composableBuilder(
    column: $table.quietEnd,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PreferencesAnnotationComposer
    extends Composer<_$AppDatabase, Preferences> {
  $PreferencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get baselineMode => $composableBuilder(
    column: $table.baselineMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get goals =>
      $composableBuilder(column: $table.goals, builder: (column) => column);

  GeneratedColumn<String> get workdays =>
      $composableBuilder(column: $table.workdays, builder: (column) => column);

  GeneratedColumn<int> get arrivalMinute => $composableBuilder(
    column: $table.arrivalMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietStart => $composableBuilder(
    column: $table.quietStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietEnd =>
      $composableBuilder(column: $table.quietEnd, builder: (column) => column);
}

class $PreferencesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Preferences,
          Preference,
          $PreferencesFilterComposer,
          $PreferencesOrderingComposer,
          $PreferencesAnnotationComposer,
          $PreferencesCreateCompanionBuilder,
          $PreferencesUpdateCompanionBuilder,
          (Preference, BaseReferences<_$AppDatabase, Preferences, Preference>),
          Preference,
          PrefetchHooks Function()
        > {
  $PreferencesTableManager(_$AppDatabase db, Preferences table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PreferencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PreferencesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PreferencesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> baselineMode = const Value.absent(),
                Value<String> goals = const Value.absent(),
                Value<String> workdays = const Value.absent(),
                Value<int> arrivalMinute = const Value.absent(),
                Value<int> quietStart = const Value.absent(),
                Value<int> quietEnd = const Value.absent(),
              }) => PreferencesCompanion(
                id: id,
                onboardingDone: onboardingDone,
                themeMode: themeMode,
                baselineMode: baselineMode,
                goals: goals,
                workdays: workdays,
                arrivalMinute: arrivalMinute,
                quietStart: quietStart,
                quietEnd: quietEnd,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> baselineMode = const Value.absent(),
                Value<String> goals = const Value.absent(),
                Value<String> workdays = const Value.absent(),
                Value<int> arrivalMinute = const Value.absent(),
                Value<int> quietStart = const Value.absent(),
                Value<int> quietEnd = const Value.absent(),
              }) => PreferencesCompanion.insert(
                id: id,
                onboardingDone: onboardingDone,
                themeMode: themeMode,
                baselineMode: baselineMode,
                goals: goals,
                workdays: workdays,
                arrivalMinute: arrivalMinute,
                quietStart: quietStart,
                quietEnd: quietEnd,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Preferences, Preference>(table),
                  BaseReferences<_$AppDatabase, Preferences, Preference>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PreferencesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Preferences,
      Preference,
      $PreferencesFilterComposer,
      $PreferencesOrderingComposer,
      $PreferencesAnnotationComposer,
      $PreferencesCreateCompanionBuilder,
      $PreferencesUpdateCompanionBuilder,
      (Preference, BaseReferences<_$AppDatabase, Preferences, Preference>),
      Preference,
      PrefetchHooks Function()
    >;
typedef $TasksCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String categoryId,
  required String draftJson,
  Value<String?> effectiveFrom,
  Value<int?> archivedAt,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $TasksUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> categoryId,
  Value<String> draftJson,
  Value<String?> effectiveFrom,
  Value<int?> archivedAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $TasksReferences
    extends BaseReferences<_$AppDatabase, Tasks, Task> {
  $TasksReferences(super.$_db, super.$_table, super.$_typedResult);

  static Categories _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('tasks__category_id__categories__id');

  $CategoriesProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $CategoriesTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Occurrences, List<Occurrence>>
  _occurrencesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.occurrences,
    aliasName: 'tasks__id__occurrences__task_id',
  );

  $OccurrencesProcessedTableManager get occurrencesRefs {
    final manager = $OccurrencesTableManager(
      $_db,
      $_db.occurrences,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_occurrencesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TasksFilterComposer extends Composer<_$AppDatabase, Tasks> {
  $TasksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draftJson => $composableBuilder(
    column: $table.draftJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $CategoriesFilterComposer get categoryId {
    final $CategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> occurrencesRefs(
    Expression<bool> Function($OccurrencesFilterComposer f) f,
  ) {
    final $OccurrencesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesFilterComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TasksOrderingComposer extends Composer<_$AppDatabase, Tasks> {
  $TasksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draftJson => $composableBuilder(
    column: $table.draftJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $CategoriesOrderingComposer get categoryId {
    final $CategoriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TasksAnnotationComposer extends Composer<_$AppDatabase, Tasks> {
  $TasksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get draftJson =>
      $composableBuilder(column: $table.draftJson, builder: (column) => column);

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $CategoriesAnnotationComposer get categoryId {
    final $CategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> occurrencesRefs<T extends Object>(
    Expression<T> Function($OccurrencesAnnotationComposer a) f,
  ) {
    final $OccurrencesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesAnnotationComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TasksTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Tasks,
          Task,
          $TasksFilterComposer,
          $TasksOrderingComposer,
          $TasksAnnotationComposer,
          $TasksCreateCompanionBuilder,
          $TasksUpdateCompanionBuilder,
          (Task, $TasksReferences),
          Task,
          PrefetchHooks Function({bool categoryId, bool occurrencesRefs})
        > {
  $TasksTableManager(_$AppDatabase db, Tasks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TasksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TasksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TasksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> draftJson = const Value.absent(),
                Value<String?> effectiveFrom = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                categoryId: categoryId,
                draftJson: draftJson,
                effectiveFrom: effectiveFrom,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String categoryId,
                required String draftJson,
                Value<String?> effectiveFrom = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                categoryId: categoryId,
                draftJson: draftJson,
                effectiveFrom: effectiveFrom,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tasks, Task>(table),
                  $TasksReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({categoryId = false, occurrencesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (occurrencesRefs) db.occurrences,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $TasksReferences._categoryIdTable(
                              db,
                            ),
                            referencedColumn: $TasksReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (occurrencesRefs)
                        await $_getPrefetchedDataByColumns<
                          Task,
                          Tasks,
                          Occurrence,
                          Occurrences
                        >(
                          currentTable: table,
                          referencedTable: $TasksReferences
                              ._occurrencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TasksReferences(db, table, p0).occurrencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $TasksProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Tasks,
      Task,
      $TasksFilterComposer,
      $TasksOrderingComposer,
      $TasksAnnotationComposer,
      $TasksCreateCompanionBuilder,
      $TasksUpdateCompanionBuilder,
      (Task, $TasksReferences),
      Task,
      PrefetchHooks Function({bool categoryId, bool occurrencesRefs})
    >;
typedef $OccurrencesCreateCompanionBuilder = OccurrencesCompanion Function({
  required String id,
  required String taskId,
  required String recurrenceKey,
  Value<String?> originalDate,
  Value<int?> originalDueAt,
  Value<String?> localDate,
  Value<int?> dueAt,
  Value<String?> zoneId,
  required String snapshot,
  Value<String> completedSteps,
  Value<String> status,
  Value<bool> isException,
  Value<int?> firstStartedAt,
  Value<int?> completedAt,
  Value<int?> skippedAt,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $OccurrencesUpdateCompanionBuilder = OccurrencesCompanion Function({
  Value<String> id,
  Value<String> taskId,
  Value<String> recurrenceKey,
  Value<String?> originalDate,
  Value<int?> originalDueAt,
  Value<String?> localDate,
  Value<int?> dueAt,
  Value<String?> zoneId,
  Value<String> snapshot,
  Value<String> completedSteps,
  Value<String> status,
  Value<bool> isException,
  Value<int?> firstStartedAt,
  Value<int?> completedAt,
  Value<int?> skippedAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $OccurrencesReferences
    extends BaseReferences<_$AppDatabase, Occurrences, Occurrence> {
  $OccurrencesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Tasks _taskIdTable(_$AppDatabase db) =>
      db.tasks.createAlias('occurrences__task_id__tasks__id');

  $TasksProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $TasksTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<NotificationJobs, List<NotificationJob>>
  _notificationJobsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.notificationJobs,
    aliasName: 'occurrences__id__notification_jobs__occurrence_id',
  );

  $NotificationJobsProcessedTableManager get notificationJobsRefs {
    final manager = $NotificationJobsTableManager(
      $_db,
      $_db.notificationJobs,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationJobsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<TaskEvents, List<TaskEvent>> _taskEventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.taskEvents,
    aliasName: 'occurrences__id__task_events__occurrence_id',
  );

  $TaskEventsProcessedTableManager get taskEventsRefs {
    final manager = $TaskEventsTableManager(
      $_db,
      $_db.taskEvents,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $OccurrencesFilterComposer extends Composer<_$AppDatabase, Occurrences> {
  $OccurrencesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceKey => $composableBuilder(
    column: $table.recurrenceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalDueAt => $composableBuilder(
    column: $table.originalDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zoneId => $composableBuilder(
    column: $table.zoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedSteps => $composableBuilder(
    column: $table.completedSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isException => $composableBuilder(
    column: $table.isException,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstStartedAt => $composableBuilder(
    column: $table.firstStartedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skippedAt => $composableBuilder(
    column: $table.skippedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $TasksFilterComposer get taskId {
    final $TasksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TasksFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> notificationJobsRefs(
    Expression<bool> Function($NotificationJobsFilterComposer f) f,
  ) {
    final $NotificationJobsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notificationJobs,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $NotificationJobsFilterComposer(
            $db: $db,
            $table: $db.notificationJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> taskEventsRefs(
    Expression<bool> Function($TaskEventsFilterComposer f) f,
  ) {
    final $TaskEventsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskEvents,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TaskEventsFilterComposer(
            $db: $db,
            $table: $db.taskEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OccurrencesOrderingComposer
    extends Composer<_$AppDatabase, Occurrences> {
  $OccurrencesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceKey => $composableBuilder(
    column: $table.recurrenceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalDueAt => $composableBuilder(
    column: $table.originalDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zoneId => $composableBuilder(
    column: $table.zoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedSteps => $composableBuilder(
    column: $table.completedSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isException => $composableBuilder(
    column: $table.isException,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstStartedAt => $composableBuilder(
    column: $table.firstStartedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skippedAt => $composableBuilder(
    column: $table.skippedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $TasksOrderingComposer get taskId {
    final $TasksOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TasksOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OccurrencesAnnotationComposer
    extends Composer<_$AppDatabase, Occurrences> {
  $OccurrencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recurrenceKey => $composableBuilder(
    column: $table.recurrenceKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originalDueAt => $composableBuilder(
    column: $table.originalDueAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get zoneId =>
      $composableBuilder(column: $table.zoneId, builder: (column) => column);

  GeneratedColumn<String> get snapshot =>
      $composableBuilder(column: $table.snapshot, builder: (column) => column);

  GeneratedColumn<String> get completedSteps => $composableBuilder(
    column: $table.completedSteps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isException => $composableBuilder(
    column: $table.isException,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstStartedAt => $composableBuilder(
    column: $table.firstStartedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get skippedAt =>
      $composableBuilder(column: $table.skippedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $TasksAnnotationComposer get taskId {
    final $TasksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TasksAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> notificationJobsRefs<T extends Object>(
    Expression<T> Function($NotificationJobsAnnotationComposer a) f,
  ) {
    final $NotificationJobsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notificationJobs,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $NotificationJobsAnnotationComposer(
            $db: $db,
            $table: $db.notificationJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> taskEventsRefs<T extends Object>(
    Expression<T> Function($TaskEventsAnnotationComposer a) f,
  ) {
    final $TaskEventsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskEvents,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TaskEventsAnnotationComposer(
            $db: $db,
            $table: $db.taskEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OccurrencesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Occurrences,
          Occurrence,
          $OccurrencesFilterComposer,
          $OccurrencesOrderingComposer,
          $OccurrencesAnnotationComposer,
          $OccurrencesCreateCompanionBuilder,
          $OccurrencesUpdateCompanionBuilder,
          (Occurrence, $OccurrencesReferences),
          Occurrence,
          PrefetchHooks Function({
            bool taskId,
            bool notificationJobsRefs,
            bool taskEventsRefs,
          })
        > {
  $OccurrencesTableManager(_$AppDatabase db, Occurrences table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OccurrencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OccurrencesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OccurrencesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> recurrenceKey = const Value.absent(),
                Value<String?> originalDate = const Value.absent(),
                Value<int?> originalDueAt = const Value.absent(),
                Value<String?> localDate = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<String?> zoneId = const Value.absent(),
                Value<String> snapshot = const Value.absent(),
                Value<String> completedSteps = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isException = const Value.absent(),
                Value<int?> firstStartedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> skippedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OccurrencesCompanion(
                id: id,
                taskId: taskId,
                recurrenceKey: recurrenceKey,
                originalDate: originalDate,
                originalDueAt: originalDueAt,
                localDate: localDate,
                dueAt: dueAt,
                zoneId: zoneId,
                snapshot: snapshot,
                completedSteps: completedSteps,
                status: status,
                isException: isException,
                firstStartedAt: firstStartedAt,
                completedAt: completedAt,
                skippedAt: skippedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String taskId,
                required String recurrenceKey,
                Value<String?> originalDate = const Value.absent(),
                Value<int?> originalDueAt = const Value.absent(),
                Value<String?> localDate = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<String?> zoneId = const Value.absent(),
                required String snapshot,
                Value<String> completedSteps = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isException = const Value.absent(),
                Value<int?> firstStartedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> skippedAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OccurrencesCompanion.insert(
                id: id,
                taskId: taskId,
                recurrenceKey: recurrenceKey,
                originalDate: originalDate,
                originalDueAt: originalDueAt,
                localDate: localDate,
                dueAt: dueAt,
                zoneId: zoneId,
                snapshot: snapshot,
                completedSteps: completedSteps,
                status: status,
                isException: isException,
                firstStartedAt: firstStartedAt,
                completedAt: completedAt,
                skippedAt: skippedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Occurrences, Occurrence>(table),
                  $OccurrencesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                taskId = false,
                notificationJobsRefs = false,
                taskEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notificationJobsRefs) db.notificationJobs,
                    if (taskEventsRefs) db.taskEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (taskId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.taskId,
                            referencedTable: $OccurrencesReferences
                                ._taskIdTable(db),
                            referencedColumn: $OccurrencesReferences
                                ._taskIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notificationJobsRefs)
                        await $_getPrefetchedDataByColumns<
                          Occurrence,
                          Occurrences,
                          NotificationJob,
                          NotificationJobs
                        >(
                          currentTable: table,
                          referencedTable: $OccurrencesReferences
                              ._notificationJobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OccurrencesReferences(
                                db,
                                table,
                                p0,
                              ).notificationJobsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                      if (taskEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Occurrence,
                          Occurrences,
                          TaskEvent,
                          TaskEvents
                        >(
                          currentTable: table,
                          referencedTable: $OccurrencesReferences
                              ._taskEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OccurrencesReferences(
                                db,
                                table,
                                p0,
                              ).taskEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $OccurrencesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Occurrences,
      Occurrence,
      $OccurrencesFilterComposer,
      $OccurrencesOrderingComposer,
      $OccurrencesAnnotationComposer,
      $OccurrencesCreateCompanionBuilder,
      $OccurrencesUpdateCompanionBuilder,
      (Occurrence, $OccurrencesReferences),
      Occurrence,
      PrefetchHooks Function({
        bool taskId,
        bool notificationJobsRefs,
        bool taskEventsRefs,
      })
    >;
typedef $NotificationJobsCreateCompanionBuilder =
    NotificationJobsCompanion Function({
      Value<int> platformId,
      required String occurrenceId,
      Value<int?> snoozeAt,
    });
typedef $NotificationJobsUpdateCompanionBuilder =
    NotificationJobsCompanion Function({
      Value<int> platformId,
      Value<String> occurrenceId,
      Value<int?> snoozeAt,
    });

final class $NotificationJobsReferences
    extends BaseReferences<_$AppDatabase, NotificationJobs, NotificationJob> {
  $NotificationJobsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Occurrences _occurrenceIdTable(_$AppDatabase db) => db.occurrences
      .createAlias('notification_jobs__occurrence_id__occurrences__id');

  $OccurrencesProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $OccurrencesTableManager(
      $_db,
      $_db.occurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $NotificationJobsFilterComposer
    extends Composer<_$AppDatabase, NotificationJobs> {
  $NotificationJobsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeAt => $composableBuilder(
    column: $table.snoozeAt,
    builder: (column) => ColumnFilters(column),
  );

  $OccurrencesFilterComposer get occurrenceId {
    final $OccurrencesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesFilterComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $NotificationJobsOrderingComposer
    extends Composer<_$AppDatabase, NotificationJobs> {
  $NotificationJobsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeAt => $composableBuilder(
    column: $table.snoozeAt,
    builder: (column) => ColumnOrderings(column),
  );

  $OccurrencesOrderingComposer get occurrenceId {
    final $OccurrencesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesOrderingComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $NotificationJobsAnnotationComposer
    extends Composer<_$AppDatabase, NotificationJobs> {
  $NotificationJobsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeAt =>
      $composableBuilder(column: $table.snoozeAt, builder: (column) => column);

  $OccurrencesAnnotationComposer get occurrenceId {
    final $OccurrencesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesAnnotationComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $NotificationJobsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          NotificationJobs,
          NotificationJob,
          $NotificationJobsFilterComposer,
          $NotificationJobsOrderingComposer,
          $NotificationJobsAnnotationComposer,
          $NotificationJobsCreateCompanionBuilder,
          $NotificationJobsUpdateCompanionBuilder,
          (NotificationJob, $NotificationJobsReferences),
          NotificationJob,
          PrefetchHooks Function({bool occurrenceId})
        > {
  $NotificationJobsTableManager(_$AppDatabase db, NotificationJobs table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $NotificationJobsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $NotificationJobsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $NotificationJobsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> platformId = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<int?> snoozeAt = const Value.absent(),
              }) => NotificationJobsCompanion(
                platformId: platformId,
                occurrenceId: occurrenceId,
                snoozeAt: snoozeAt,
              ),
          createCompanionCallback:
              ({
                Value<int> platformId = const Value.absent(),
                required String occurrenceId,
                Value<int?> snoozeAt = const Value.absent(),
              }) => NotificationJobsCompanion.insert(
                platformId: platformId,
                occurrenceId: occurrenceId,
                snoozeAt: snoozeAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<NotificationJobs, NotificationJob>(table),
                  $NotificationJobsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occurrenceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (occurrenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.occurrenceId,
                        referencedTable: $NotificationJobsReferences
                            ._occurrenceIdTable(db),
                        referencedColumn: $NotificationJobsReferences
                            ._occurrenceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $NotificationJobsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      NotificationJobs,
      NotificationJob,
      $NotificationJobsFilterComposer,
      $NotificationJobsOrderingComposer,
      $NotificationJobsAnnotationComposer,
      $NotificationJobsCreateCompanionBuilder,
      $NotificationJobsUpdateCompanionBuilder,
      (NotificationJob, $NotificationJobsReferences),
      NotificationJob,
      PrefetchHooks Function({bool occurrenceId})
    >;
typedef $TaskEventsCreateCompanionBuilder = TaskEventsCompanion Function({
  required String id,
  required String occurrenceId,
  required String kind,
  required int atUtc,
  Value<String?> commandId,
  Value<int> rowid,
});
typedef $TaskEventsUpdateCompanionBuilder = TaskEventsCompanion Function({
  Value<String> id,
  Value<String> occurrenceId,
  Value<String> kind,
  Value<int> atUtc,
  Value<String?> commandId,
  Value<int> rowid,
});

final class $TaskEventsReferences
    extends BaseReferences<_$AppDatabase, TaskEvents, TaskEvent> {
  $TaskEventsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Occurrences _occurrenceIdTable(_$AppDatabase db) =>
      db.occurrences.createAlias('task_events__occurrence_id__occurrences__id');

  $OccurrencesProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $OccurrencesTableManager(
      $_db,
      $_db.occurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $TaskEventsFilterComposer extends Composer<_$AppDatabase, TaskEvents> {
  $TaskEventsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atUtc => $composableBuilder(
    column: $table.atUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commandId => $composableBuilder(
    column: $table.commandId,
    builder: (column) => ColumnFilters(column),
  );

  $OccurrencesFilterComposer get occurrenceId {
    final $OccurrencesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesFilterComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TaskEventsOrderingComposer extends Composer<_$AppDatabase, TaskEvents> {
  $TaskEventsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atUtc => $composableBuilder(
    column: $table.atUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commandId => $composableBuilder(
    column: $table.commandId,
    builder: (column) => ColumnOrderings(column),
  );

  $OccurrencesOrderingComposer get occurrenceId {
    final $OccurrencesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesOrderingComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TaskEventsAnnotationComposer
    extends Composer<_$AppDatabase, TaskEvents> {
  $TaskEventsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get atUtc =>
      $composableBuilder(column: $table.atUtc, builder: (column) => column);

  GeneratedColumn<String> get commandId =>
      $composableBuilder(column: $table.commandId, builder: (column) => column);

  $OccurrencesAnnotationComposer get occurrenceId {
    final $OccurrencesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OccurrencesAnnotationComposer(
            $db: $db,
            $table: $db.occurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TaskEventsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TaskEvents,
          TaskEvent,
          $TaskEventsFilterComposer,
          $TaskEventsOrderingComposer,
          $TaskEventsAnnotationComposer,
          $TaskEventsCreateCompanionBuilder,
          $TaskEventsUpdateCompanionBuilder,
          (TaskEvent, $TaskEventsReferences),
          TaskEvent,
          PrefetchHooks Function({bool occurrenceId})
        > {
  $TaskEventsTableManager(_$AppDatabase db, TaskEvents table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TaskEventsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TaskEventsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TaskEventsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> atUtc = const Value.absent(),
                Value<String?> commandId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskEventsCompanion(
                id: id,
                occurrenceId: occurrenceId,
                kind: kind,
                atUtc: atUtc,
                commandId: commandId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String occurrenceId,
                required String kind,
                required int atUtc,
                Value<String?> commandId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskEventsCompanion.insert(
                id: id,
                occurrenceId: occurrenceId,
                kind: kind,
                atUtc: atUtc,
                commandId: commandId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TaskEvents, TaskEvent>(table),
                  $TaskEventsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occurrenceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (occurrenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.occurrenceId,
                        referencedTable: $TaskEventsReferences
                            ._occurrenceIdTable(db),
                        referencedColumn: $TaskEventsReferences
                            ._occurrenceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $TaskEventsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      TaskEvents,
      TaskEvent,
      $TaskEventsFilterComposer,
      $TaskEventsOrderingComposer,
      $TaskEventsAnnotationComposer,
      $TaskEventsCreateCompanionBuilder,
      $TaskEventsUpdateCompanionBuilder,
      (TaskEvent, $TaskEventsReferences),
      TaskEvent,
      PrefetchHooks Function({bool occurrenceId})
    >;
typedef $EffectJobsCreateCompanionBuilder = EffectJobsCompanion Function({
  required String kind,
  required int requestedRevision,
  Value<int> rowid,
});
typedef $EffectJobsUpdateCompanionBuilder = EffectJobsCompanion Function({
  Value<String> kind,
  Value<int> requestedRevision,
  Value<int> rowid,
});

class $EffectJobsFilterComposer extends Composer<_$AppDatabase, EffectJobs> {
  $EffectJobsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requestedRevision => $composableBuilder(
    column: $table.requestedRevision,
    builder: (column) => ColumnFilters(column),
  );
}

class $EffectJobsOrderingComposer extends Composer<_$AppDatabase, EffectJobs> {
  $EffectJobsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requestedRevision => $composableBuilder(
    column: $table.requestedRevision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $EffectJobsAnnotationComposer
    extends Composer<_$AppDatabase, EffectJobs> {
  $EffectJobsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get requestedRevision => $composableBuilder(
    column: $table.requestedRevision,
    builder: (column) => column,
  );
}

class $EffectJobsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          EffectJobs,
          EffectJob,
          $EffectJobsFilterComposer,
          $EffectJobsOrderingComposer,
          $EffectJobsAnnotationComposer,
          $EffectJobsCreateCompanionBuilder,
          $EffectJobsUpdateCompanionBuilder,
          (EffectJob, BaseReferences<_$AppDatabase, EffectJobs, EffectJob>),
          EffectJob,
          PrefetchHooks Function()
        > {
  $EffectJobsTableManager(_$AppDatabase db, EffectJobs table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EffectJobsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EffectJobsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EffectJobsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<int> requestedRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EffectJobsCompanion(
                kind: kind,
                requestedRevision: requestedRevision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required int requestedRevision,
                Value<int> rowid = const Value.absent(),
              }) => EffectJobsCompanion.insert(
                kind: kind,
                requestedRevision: requestedRevision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<EffectJobs, EffectJob>(table),
                  BaseReferences<_$AppDatabase, EffectJobs, EffectJob>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $EffectJobsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      EffectJobs,
      EffectJob,
      $EffectJobsFilterComposer,
      $EffectJobsOrderingComposer,
      $EffectJobsAnnotationComposer,
      $EffectJobsCreateCompanionBuilder,
      $EffectJobsUpdateCompanionBuilder,
      (EffectJob, BaseReferences<_$AppDatabase, EffectJobs, EffectJob>),
      EffectJob,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $CategoriesTableManager get categories =>
      $CategoriesTableManager(_db, _db.categories);
  $PreferencesTableManager get preferences =>
      $PreferencesTableManager(_db, _db.preferences);
  $TasksTableManager get tasks => $TasksTableManager(_db, _db.tasks);
  $OccurrencesTableManager get occurrences =>
      $OccurrencesTableManager(_db, _db.occurrences);
  $NotificationJobsTableManager get notificationJobs =>
      $NotificationJobsTableManager(_db, _db.notificationJobs);
  $TaskEventsTableManager get taskEvents =>
      $TaskEventsTableManager(_db, _db.taskEvents);
  $EffectJobsTableManager get effectJobs =>
      $EffectJobsTableManager(_db, _db.effectJobs);
}
