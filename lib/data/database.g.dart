// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PlayersTable extends Players with TableInfo<$PlayersTable, Player> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradeLevelMeta = const VerificationMeta(
    'gradeLevel',
  );
  @override
  late final GeneratedColumn<int> gradeLevel = GeneratedColumn<int>(
    'grade_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lifetimeCoinsEarnedMeta =
      const VerificationMeta('lifetimeCoinsEarned');
  @override
  late final GeneratedColumn<int> lifetimeCoinsEarned = GeneratedColumn<int>(
    'lifetime_coins_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _creditBalanceMeta = const VerificationMeta(
    'creditBalance',
  );
  @override
  late final GeneratedColumn<int> creditBalance = GeneratedColumn<int>(
    'credit_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _streakCountMeta = const VerificationMeta(
    'streakCount',
  );
  @override
  late final GeneratedColumn<int> streakCount = GeneratedColumn<int>(
    'streak_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _roundsPlayedMeta = const VerificationMeta(
    'roundsPlayed',
  );
  @override
  late final GeneratedColumn<int> roundsPlayed = GeneratedColumn<int>(
    'rounds_played',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _guideStepMeta = const VerificationMeta(
    'guideStep',
  );
  @override
  late final GeneratedColumn<int> guideStep = GeneratedColumn<int>(
    'guide_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _guideHintsMeta = const VerificationMeta(
    'guideHints',
  );
  @override
  late final GeneratedColumn<int> guideHints = GeneratedColumn<int>(
    'guide_hints',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextBuildingTypeIdMeta =
      const VerificationMeta('nextBuildingTypeId');
  @override
  late final GeneratedColumn<String> nextBuildingTypeId =
      GeneratedColumn<String>(
        'next_building_type_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarConfigMeta = const VerificationMeta(
    'avatarConfig',
  );
  @override
  late final GeneratedColumn<String> avatarConfig = GeneratedColumn<String>(
    'avatar_config',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    gradeLevel,
    lifetimeCoinsEarned,
    creditBalance,
    streakCount,
    roundsPlayed,
    guideStep,
    guideHints,
    nextBuildingTypeId,
    createdAt,
    avatarConfig,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<Player> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('grade_level')) {
      context.handle(
        _gradeLevelMeta,
        gradeLevel.isAcceptableOrUnknown(data['grade_level']!, _gradeLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeLevelMeta);
    }
    if (data.containsKey('lifetime_coins_earned')) {
      context.handle(
        _lifetimeCoinsEarnedMeta,
        lifetimeCoinsEarned.isAcceptableOrUnknown(
          data['lifetime_coins_earned']!,
          _lifetimeCoinsEarnedMeta,
        ),
      );
    }
    if (data.containsKey('credit_balance')) {
      context.handle(
        _creditBalanceMeta,
        creditBalance.isAcceptableOrUnknown(
          data['credit_balance']!,
          _creditBalanceMeta,
        ),
      );
    }
    if (data.containsKey('streak_count')) {
      context.handle(
        _streakCountMeta,
        streakCount.isAcceptableOrUnknown(
          data['streak_count']!,
          _streakCountMeta,
        ),
      );
    }
    if (data.containsKey('rounds_played')) {
      context.handle(
        _roundsPlayedMeta,
        roundsPlayed.isAcceptableOrUnknown(
          data['rounds_played']!,
          _roundsPlayedMeta,
        ),
      );
    }
    if (data.containsKey('guide_step')) {
      context.handle(
        _guideStepMeta,
        guideStep.isAcceptableOrUnknown(data['guide_step']!, _guideStepMeta),
      );
    }
    if (data.containsKey('guide_hints')) {
      context.handle(
        _guideHintsMeta,
        guideHints.isAcceptableOrUnknown(data['guide_hints']!, _guideHintsMeta),
      );
    }
    if (data.containsKey('next_building_type_id')) {
      context.handle(
        _nextBuildingTypeIdMeta,
        nextBuildingTypeId.isAcceptableOrUnknown(
          data['next_building_type_id']!,
          _nextBuildingTypeIdMeta,
        ),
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
    if (data.containsKey('avatar_config')) {
      context.handle(
        _avatarConfigMeta,
        avatarConfig.isAcceptableOrUnknown(
          data['avatar_config']!,
          _avatarConfigMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Player map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Player(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      gradeLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grade_level'],
      )!,
      lifetimeCoinsEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lifetime_coins_earned'],
      )!,
      creditBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_balance'],
      )!,
      streakCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_count'],
      )!,
      roundsPlayed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rounds_played'],
      )!,
      guideStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}guide_step'],
      )!,
      guideHints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}guide_hints'],
      )!,
      nextBuildingTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_building_type_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      avatarConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_config'],
      ),
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class Player extends DataClass implements Insertable<Player> {
  final int id;
  final String name;
  final int gradeLevel;

  /// Coins lifetime earned — never decreases; literally "total seconds
  /// studied". Gate input on `BuildingType.unlockRule.minLifetimeCoins`.
  /// There is no spending balance: a coin only exists inside a construction
  /// site (see `ConstructionSites`; city_builder.md §8.3).
  final int lifetimeCoinsEarned;

  /// Coins refunded by cancelled construction sites, waiting to be put into
  /// another site with *Use credit* (city_builder.md §8.11, revised
  /// 2026-09-20). Only ever filled by a refund — never by play — so it stays
  /// at 0 for a player who never cancels, and the UI hides it then.
  final int creditBalance;

  /// Consecutive correct answers: +1 per correct, reset to 0 on a wrong one.
  /// Uncapped (shown as "N in a row!"); coin pay tops out at `kStreakCap`.
  /// Global per player and persistent across sessions — the opening ramp
  /// doubles as a tutorial.
  final int streakCount;

  /// The game's "round" clock: a monotonic count of questions this player has
  /// answered. Persists across sessions and never decreases. Drives building
  /// age (a placement stamps the current value into `placedAtRound`, and age =
  /// current value − that stamp) and round-based bubble rotation.
  final int roundsPlayed;

  /// Chapter one progress (city_builder.md §10.4): 0–2 = the scripted
  /// letter the player is on (home, school, park), 3 = the hand-over letter
  /// is due, `kChapterOneDone` (4) = free play. Players from before the
  /// guide existed are migrated straight to done.
  final int guideStep;

  /// Bitmask of one-time gesture hints already shown (`GuideHint` bits):
  /// the animated hand for Place here, the wheel fling, and the answer.
  final int guideHints;

  /// The building the player wanted when a refused placement sent them to
  /// Expand city (city_builder.md §11, E7): a one-slot memory, shown as a
  /// chip while the land site runs and proposed on the new land when it
  /// opens. Null when nothing is remembered.
  final String? nextBuildingTypeId;
  final DateTime createdAt;
  final String? avatarConfig;
  const Player({
    required this.id,
    required this.name,
    required this.gradeLevel,
    required this.lifetimeCoinsEarned,
    required this.creditBalance,
    required this.streakCount,
    required this.roundsPlayed,
    required this.guideStep,
    required this.guideHints,
    this.nextBuildingTypeId,
    required this.createdAt,
    this.avatarConfig,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['grade_level'] = Variable<int>(gradeLevel);
    map['lifetime_coins_earned'] = Variable<int>(lifetimeCoinsEarned);
    map['credit_balance'] = Variable<int>(creditBalance);
    map['streak_count'] = Variable<int>(streakCount);
    map['rounds_played'] = Variable<int>(roundsPlayed);
    map['guide_step'] = Variable<int>(guideStep);
    map['guide_hints'] = Variable<int>(guideHints);
    if (!nullToAbsent || nextBuildingTypeId != null) {
      map['next_building_type_id'] = Variable<String>(nextBuildingTypeId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || avatarConfig != null) {
      map['avatar_config'] = Variable<String>(avatarConfig);
    }
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      name: Value(name),
      gradeLevel: Value(gradeLevel),
      lifetimeCoinsEarned: Value(lifetimeCoinsEarned),
      creditBalance: Value(creditBalance),
      streakCount: Value(streakCount),
      roundsPlayed: Value(roundsPlayed),
      guideStep: Value(guideStep),
      guideHints: Value(guideHints),
      nextBuildingTypeId: nextBuildingTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(nextBuildingTypeId),
      createdAt: Value(createdAt),
      avatarConfig: avatarConfig == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarConfig),
    );
  }

  factory Player.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Player(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      gradeLevel: serializer.fromJson<int>(json['gradeLevel']),
      lifetimeCoinsEarned: serializer.fromJson<int>(
        json['lifetimeCoinsEarned'],
      ),
      creditBalance: serializer.fromJson<int>(json['creditBalance']),
      streakCount: serializer.fromJson<int>(json['streakCount']),
      roundsPlayed: serializer.fromJson<int>(json['roundsPlayed']),
      guideStep: serializer.fromJson<int>(json['guideStep']),
      guideHints: serializer.fromJson<int>(json['guideHints']),
      nextBuildingTypeId: serializer.fromJson<String?>(
        json['nextBuildingTypeId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      avatarConfig: serializer.fromJson<String?>(json['avatarConfig']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'gradeLevel': serializer.toJson<int>(gradeLevel),
      'lifetimeCoinsEarned': serializer.toJson<int>(lifetimeCoinsEarned),
      'creditBalance': serializer.toJson<int>(creditBalance),
      'streakCount': serializer.toJson<int>(streakCount),
      'roundsPlayed': serializer.toJson<int>(roundsPlayed),
      'guideStep': serializer.toJson<int>(guideStep),
      'guideHints': serializer.toJson<int>(guideHints),
      'nextBuildingTypeId': serializer.toJson<String?>(nextBuildingTypeId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'avatarConfig': serializer.toJson<String?>(avatarConfig),
    };
  }

  Player copyWith({
    int? id,
    String? name,
    int? gradeLevel,
    int? lifetimeCoinsEarned,
    int? creditBalance,
    int? streakCount,
    int? roundsPlayed,
    int? guideStep,
    int? guideHints,
    Value<String?> nextBuildingTypeId = const Value.absent(),
    DateTime? createdAt,
    Value<String?> avatarConfig = const Value.absent(),
  }) => Player(
    id: id ?? this.id,
    name: name ?? this.name,
    gradeLevel: gradeLevel ?? this.gradeLevel,
    lifetimeCoinsEarned: lifetimeCoinsEarned ?? this.lifetimeCoinsEarned,
    creditBalance: creditBalance ?? this.creditBalance,
    streakCount: streakCount ?? this.streakCount,
    roundsPlayed: roundsPlayed ?? this.roundsPlayed,
    guideStep: guideStep ?? this.guideStep,
    guideHints: guideHints ?? this.guideHints,
    nextBuildingTypeId: nextBuildingTypeId.present
        ? nextBuildingTypeId.value
        : this.nextBuildingTypeId,
    createdAt: createdAt ?? this.createdAt,
    avatarConfig: avatarConfig.present ? avatarConfig.value : this.avatarConfig,
  );
  Player copyWithCompanion(PlayersCompanion data) {
    return Player(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      gradeLevel: data.gradeLevel.present
          ? data.gradeLevel.value
          : this.gradeLevel,
      lifetimeCoinsEarned: data.lifetimeCoinsEarned.present
          ? data.lifetimeCoinsEarned.value
          : this.lifetimeCoinsEarned,
      creditBalance: data.creditBalance.present
          ? data.creditBalance.value
          : this.creditBalance,
      streakCount: data.streakCount.present
          ? data.streakCount.value
          : this.streakCount,
      roundsPlayed: data.roundsPlayed.present
          ? data.roundsPlayed.value
          : this.roundsPlayed,
      guideStep: data.guideStep.present ? data.guideStep.value : this.guideStep,
      guideHints: data.guideHints.present
          ? data.guideHints.value
          : this.guideHints,
      nextBuildingTypeId: data.nextBuildingTypeId.present
          ? data.nextBuildingTypeId.value
          : this.nextBuildingTypeId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      avatarConfig: data.avatarConfig.present
          ? data.avatarConfig.value
          : this.avatarConfig,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Player(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('gradeLevel: $gradeLevel, ')
          ..write('lifetimeCoinsEarned: $lifetimeCoinsEarned, ')
          ..write('creditBalance: $creditBalance, ')
          ..write('streakCount: $streakCount, ')
          ..write('roundsPlayed: $roundsPlayed, ')
          ..write('guideStep: $guideStep, ')
          ..write('guideHints: $guideHints, ')
          ..write('nextBuildingTypeId: $nextBuildingTypeId, ')
          ..write('createdAt: $createdAt, ')
          ..write('avatarConfig: $avatarConfig')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    gradeLevel,
    lifetimeCoinsEarned,
    creditBalance,
    streakCount,
    roundsPlayed,
    guideStep,
    guideHints,
    nextBuildingTypeId,
    createdAt,
    avatarConfig,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Player &&
          other.id == this.id &&
          other.name == this.name &&
          other.gradeLevel == this.gradeLevel &&
          other.lifetimeCoinsEarned == this.lifetimeCoinsEarned &&
          other.creditBalance == this.creditBalance &&
          other.streakCount == this.streakCount &&
          other.roundsPlayed == this.roundsPlayed &&
          other.guideStep == this.guideStep &&
          other.guideHints == this.guideHints &&
          other.nextBuildingTypeId == this.nextBuildingTypeId &&
          other.createdAt == this.createdAt &&
          other.avatarConfig == this.avatarConfig);
}

class PlayersCompanion extends UpdateCompanion<Player> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> gradeLevel;
  final Value<int> lifetimeCoinsEarned;
  final Value<int> creditBalance;
  final Value<int> streakCount;
  final Value<int> roundsPlayed;
  final Value<int> guideStep;
  final Value<int> guideHints;
  final Value<String?> nextBuildingTypeId;
  final Value<DateTime> createdAt;
  final Value<String?> avatarConfig;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.gradeLevel = const Value.absent(),
    this.lifetimeCoinsEarned = const Value.absent(),
    this.creditBalance = const Value.absent(),
    this.streakCount = const Value.absent(),
    this.roundsPlayed = const Value.absent(),
    this.guideStep = const Value.absent(),
    this.guideHints = const Value.absent(),
    this.nextBuildingTypeId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.avatarConfig = const Value.absent(),
  });
  PlayersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int gradeLevel,
    this.lifetimeCoinsEarned = const Value.absent(),
    this.creditBalance = const Value.absent(),
    this.streakCount = const Value.absent(),
    this.roundsPlayed = const Value.absent(),
    this.guideStep = const Value.absent(),
    this.guideHints = const Value.absent(),
    this.nextBuildingTypeId = const Value.absent(),
    required DateTime createdAt,
    this.avatarConfig = const Value.absent(),
  }) : name = Value(name),
       gradeLevel = Value(gradeLevel),
       createdAt = Value(createdAt);
  static Insertable<Player> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? gradeLevel,
    Expression<int>? lifetimeCoinsEarned,
    Expression<int>? creditBalance,
    Expression<int>? streakCount,
    Expression<int>? roundsPlayed,
    Expression<int>? guideStep,
    Expression<int>? guideHints,
    Expression<String>? nextBuildingTypeId,
    Expression<DateTime>? createdAt,
    Expression<String>? avatarConfig,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (gradeLevel != null) 'grade_level': gradeLevel,
      if (lifetimeCoinsEarned != null)
        'lifetime_coins_earned': lifetimeCoinsEarned,
      if (creditBalance != null) 'credit_balance': creditBalance,
      if (streakCount != null) 'streak_count': streakCount,
      if (roundsPlayed != null) 'rounds_played': roundsPlayed,
      if (guideStep != null) 'guide_step': guideStep,
      if (guideHints != null) 'guide_hints': guideHints,
      if (nextBuildingTypeId != null)
        'next_building_type_id': nextBuildingTypeId,
      if (createdAt != null) 'created_at': createdAt,
      if (avatarConfig != null) 'avatar_config': avatarConfig,
    });
  }

  PlayersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? gradeLevel,
    Value<int>? lifetimeCoinsEarned,
    Value<int>? creditBalance,
    Value<int>? streakCount,
    Value<int>? roundsPlayed,
    Value<int>? guideStep,
    Value<int>? guideHints,
    Value<String?>? nextBuildingTypeId,
    Value<DateTime>? createdAt,
    Value<String?>? avatarConfig,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      lifetimeCoinsEarned: lifetimeCoinsEarned ?? this.lifetimeCoinsEarned,
      creditBalance: creditBalance ?? this.creditBalance,
      streakCount: streakCount ?? this.streakCount,
      roundsPlayed: roundsPlayed ?? this.roundsPlayed,
      guideStep: guideStep ?? this.guideStep,
      guideHints: guideHints ?? this.guideHints,
      nextBuildingTypeId: nextBuildingTypeId ?? this.nextBuildingTypeId,
      createdAt: createdAt ?? this.createdAt,
      avatarConfig: avatarConfig ?? this.avatarConfig,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (gradeLevel.present) {
      map['grade_level'] = Variable<int>(gradeLevel.value);
    }
    if (lifetimeCoinsEarned.present) {
      map['lifetime_coins_earned'] = Variable<int>(lifetimeCoinsEarned.value);
    }
    if (creditBalance.present) {
      map['credit_balance'] = Variable<int>(creditBalance.value);
    }
    if (streakCount.present) {
      map['streak_count'] = Variable<int>(streakCount.value);
    }
    if (roundsPlayed.present) {
      map['rounds_played'] = Variable<int>(roundsPlayed.value);
    }
    if (guideStep.present) {
      map['guide_step'] = Variable<int>(guideStep.value);
    }
    if (guideHints.present) {
      map['guide_hints'] = Variable<int>(guideHints.value);
    }
    if (nextBuildingTypeId.present) {
      map['next_building_type_id'] = Variable<String>(nextBuildingTypeId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (avatarConfig.present) {
      map['avatar_config'] = Variable<String>(avatarConfig.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('gradeLevel: $gradeLevel, ')
          ..write('lifetimeCoinsEarned: $lifetimeCoinsEarned, ')
          ..write('creditBalance: $creditBalance, ')
          ..write('streakCount: $streakCount, ')
          ..write('roundsPlayed: $roundsPlayed, ')
          ..write('guideStep: $guideStep, ')
          ..write('guideHints: $guideHints, ')
          ..write('nextBuildingTypeId: $nextBuildingTypeId, ')
          ..write('createdAt: $createdAt, ')
          ..write('avatarConfig: $avatarConfig')
          ..write(')'))
        .toString();
  }
}

class $ConceptProficienciesTable extends ConceptProficiencies
    with TableInfo<$ConceptProficienciesTable, ConceptProficiency> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConceptProficienciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id)',
    ),
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proficiencyMeta = const VerificationMeta(
    'proficiency',
  );
  @override
  late final GeneratedColumn<double> proficiency = GeneratedColumn<double>(
    'proficiency',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionsAnsweredMeta = const VerificationMeta(
    'questionsAnswered',
  );
  @override
  late final GeneratedColumn<int> questionsAnswered = GeneratedColumn<int>(
    'questions_answered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _questionsCorrectMeta = const VerificationMeta(
    'questionsCorrect',
  );
  @override
  late final GeneratedColumn<int> questionsCorrect = GeneratedColumn<int>(
    'questions_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstTryCorrectMcMeta = const VerificationMeta(
    'firstTryCorrectMc',
  );
  @override
  late final GeneratedColumn<int> firstTryCorrectMc = GeneratedColumn<int>(
    'first_try_correct_mc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstTryCorrectKeypadMeta =
      const VerificationMeta('firstTryCorrectKeypad');
  @override
  late final GeneratedColumn<int> firstTryCorrectKeypad = GeneratedColumn<int>(
    'first_try_correct_keypad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUpdatedAtMeta = const VerificationMeta(
    'lastUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdatedAt =
      GeneratedColumn<DateTime>(
        'last_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    playerId,
    conceptId,
    proficiency,
    questionsAnswered,
    questionsCorrect,
    firstTryCorrectMc,
    firstTryCorrectKeypad,
    lastUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'concept_proficiencies';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConceptProficiency> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('proficiency')) {
      context.handle(
        _proficiencyMeta,
        proficiency.isAcceptableOrUnknown(
          data['proficiency']!,
          _proficiencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_proficiencyMeta);
    }
    if (data.containsKey('questions_answered')) {
      context.handle(
        _questionsAnsweredMeta,
        questionsAnswered.isAcceptableOrUnknown(
          data['questions_answered']!,
          _questionsAnsweredMeta,
        ),
      );
    }
    if (data.containsKey('questions_correct')) {
      context.handle(
        _questionsCorrectMeta,
        questionsCorrect.isAcceptableOrUnknown(
          data['questions_correct']!,
          _questionsCorrectMeta,
        ),
      );
    }
    if (data.containsKey('first_try_correct_mc')) {
      context.handle(
        _firstTryCorrectMcMeta,
        firstTryCorrectMc.isAcceptableOrUnknown(
          data['first_try_correct_mc']!,
          _firstTryCorrectMcMeta,
        ),
      );
    }
    if (data.containsKey('first_try_correct_keypad')) {
      context.handle(
        _firstTryCorrectKeypadMeta,
        firstTryCorrectKeypad.isAcceptableOrUnknown(
          data['first_try_correct_keypad']!,
          _firstTryCorrectKeypadMeta,
        ),
      );
    }
    if (data.containsKey('last_updated_at')) {
      context.handle(
        _lastUpdatedAtMeta,
        lastUpdatedAt.isAcceptableOrUnknown(
          data['last_updated_at']!,
          _lastUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUpdatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playerId, conceptId};
  @override
  ConceptProficiency map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConceptProficiency(
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      proficiency: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}proficiency'],
      )!,
      questionsAnswered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}questions_answered'],
      )!,
      questionsCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}questions_correct'],
      )!,
      firstTryCorrectMc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_try_correct_mc'],
      )!,
      firstTryCorrectKeypad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_try_correct_keypad'],
      )!,
      lastUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated_at'],
      )!,
    );
  }

  @override
  $ConceptProficienciesTable createAlias(String alias) {
    return $ConceptProficienciesTable(attachedDatabase, alias);
  }
}

class ConceptProficiency extends DataClass
    implements Insertable<ConceptProficiency> {
  final int playerId;
  final String conceptId;
  final double proficiency;
  final int questionsAnswered;
  final int questionsCorrect;

  /// Answers right on the first try, per input mode (plan.md Phase 15).
  /// A miss with fewer than `kEstablishedFirstTryCorrect` of these in the
  /// mode being played starts the walk-through at once; with more, the
  /// player gets one more try first. Kept per mode because typing a
  /// concept is a different skill from picking its answer, and the count
  /// starts again when the keypad unlocks.
  final int firstTryCorrectMc;
  final int firstTryCorrectKeypad;
  final DateTime lastUpdatedAt;
  const ConceptProficiency({
    required this.playerId,
    required this.conceptId,
    required this.proficiency,
    required this.questionsAnswered,
    required this.questionsCorrect,
    required this.firstTryCorrectMc,
    required this.firstTryCorrectKeypad,
    required this.lastUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['player_id'] = Variable<int>(playerId);
    map['concept_id'] = Variable<String>(conceptId);
    map['proficiency'] = Variable<double>(proficiency);
    map['questions_answered'] = Variable<int>(questionsAnswered);
    map['questions_correct'] = Variable<int>(questionsCorrect);
    map['first_try_correct_mc'] = Variable<int>(firstTryCorrectMc);
    map['first_try_correct_keypad'] = Variable<int>(firstTryCorrectKeypad);
    map['last_updated_at'] = Variable<DateTime>(lastUpdatedAt);
    return map;
  }

  ConceptProficienciesCompanion toCompanion(bool nullToAbsent) {
    return ConceptProficienciesCompanion(
      playerId: Value(playerId),
      conceptId: Value(conceptId),
      proficiency: Value(proficiency),
      questionsAnswered: Value(questionsAnswered),
      questionsCorrect: Value(questionsCorrect),
      firstTryCorrectMc: Value(firstTryCorrectMc),
      firstTryCorrectKeypad: Value(firstTryCorrectKeypad),
      lastUpdatedAt: Value(lastUpdatedAt),
    );
  }

  factory ConceptProficiency.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConceptProficiency(
      playerId: serializer.fromJson<int>(json['playerId']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
      proficiency: serializer.fromJson<double>(json['proficiency']),
      questionsAnswered: serializer.fromJson<int>(json['questionsAnswered']),
      questionsCorrect: serializer.fromJson<int>(json['questionsCorrect']),
      firstTryCorrectMc: serializer.fromJson<int>(json['firstTryCorrectMc']),
      firstTryCorrectKeypad: serializer.fromJson<int>(
        json['firstTryCorrectKeypad'],
      ),
      lastUpdatedAt: serializer.fromJson<DateTime>(json['lastUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playerId': serializer.toJson<int>(playerId),
      'conceptId': serializer.toJson<String>(conceptId),
      'proficiency': serializer.toJson<double>(proficiency),
      'questionsAnswered': serializer.toJson<int>(questionsAnswered),
      'questionsCorrect': serializer.toJson<int>(questionsCorrect),
      'firstTryCorrectMc': serializer.toJson<int>(firstTryCorrectMc),
      'firstTryCorrectKeypad': serializer.toJson<int>(firstTryCorrectKeypad),
      'lastUpdatedAt': serializer.toJson<DateTime>(lastUpdatedAt),
    };
  }

  ConceptProficiency copyWith({
    int? playerId,
    String? conceptId,
    double? proficiency,
    int? questionsAnswered,
    int? questionsCorrect,
    int? firstTryCorrectMc,
    int? firstTryCorrectKeypad,
    DateTime? lastUpdatedAt,
  }) => ConceptProficiency(
    playerId: playerId ?? this.playerId,
    conceptId: conceptId ?? this.conceptId,
    proficiency: proficiency ?? this.proficiency,
    questionsAnswered: questionsAnswered ?? this.questionsAnswered,
    questionsCorrect: questionsCorrect ?? this.questionsCorrect,
    firstTryCorrectMc: firstTryCorrectMc ?? this.firstTryCorrectMc,
    firstTryCorrectKeypad: firstTryCorrectKeypad ?? this.firstTryCorrectKeypad,
    lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
  );
  ConceptProficiency copyWithCompanion(ConceptProficienciesCompanion data) {
    return ConceptProficiency(
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      proficiency: data.proficiency.present
          ? data.proficiency.value
          : this.proficiency,
      questionsAnswered: data.questionsAnswered.present
          ? data.questionsAnswered.value
          : this.questionsAnswered,
      questionsCorrect: data.questionsCorrect.present
          ? data.questionsCorrect.value
          : this.questionsCorrect,
      firstTryCorrectMc: data.firstTryCorrectMc.present
          ? data.firstTryCorrectMc.value
          : this.firstTryCorrectMc,
      firstTryCorrectKeypad: data.firstTryCorrectKeypad.present
          ? data.firstTryCorrectKeypad.value
          : this.firstTryCorrectKeypad,
      lastUpdatedAt: data.lastUpdatedAt.present
          ? data.lastUpdatedAt.value
          : this.lastUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConceptProficiency(')
          ..write('playerId: $playerId, ')
          ..write('conceptId: $conceptId, ')
          ..write('proficiency: $proficiency, ')
          ..write('questionsAnswered: $questionsAnswered, ')
          ..write('questionsCorrect: $questionsCorrect, ')
          ..write('firstTryCorrectMc: $firstTryCorrectMc, ')
          ..write('firstTryCorrectKeypad: $firstTryCorrectKeypad, ')
          ..write('lastUpdatedAt: $lastUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    playerId,
    conceptId,
    proficiency,
    questionsAnswered,
    questionsCorrect,
    firstTryCorrectMc,
    firstTryCorrectKeypad,
    lastUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConceptProficiency &&
          other.playerId == this.playerId &&
          other.conceptId == this.conceptId &&
          other.proficiency == this.proficiency &&
          other.questionsAnswered == this.questionsAnswered &&
          other.questionsCorrect == this.questionsCorrect &&
          other.firstTryCorrectMc == this.firstTryCorrectMc &&
          other.firstTryCorrectKeypad == this.firstTryCorrectKeypad &&
          other.lastUpdatedAt == this.lastUpdatedAt);
}

class ConceptProficienciesCompanion
    extends UpdateCompanion<ConceptProficiency> {
  final Value<int> playerId;
  final Value<String> conceptId;
  final Value<double> proficiency;
  final Value<int> questionsAnswered;
  final Value<int> questionsCorrect;
  final Value<int> firstTryCorrectMc;
  final Value<int> firstTryCorrectKeypad;
  final Value<DateTime> lastUpdatedAt;
  final Value<int> rowid;
  const ConceptProficienciesCompanion({
    this.playerId = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.proficiency = const Value.absent(),
    this.questionsAnswered = const Value.absent(),
    this.questionsCorrect = const Value.absent(),
    this.firstTryCorrectMc = const Value.absent(),
    this.firstTryCorrectKeypad = const Value.absent(),
    this.lastUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConceptProficienciesCompanion.insert({
    required int playerId,
    required String conceptId,
    required double proficiency,
    this.questionsAnswered = const Value.absent(),
    this.questionsCorrect = const Value.absent(),
    this.firstTryCorrectMc = const Value.absent(),
    this.firstTryCorrectKeypad = const Value.absent(),
    required DateTime lastUpdatedAt,
    this.rowid = const Value.absent(),
  }) : playerId = Value(playerId),
       conceptId = Value(conceptId),
       proficiency = Value(proficiency),
       lastUpdatedAt = Value(lastUpdatedAt);
  static Insertable<ConceptProficiency> custom({
    Expression<int>? playerId,
    Expression<String>? conceptId,
    Expression<double>? proficiency,
    Expression<int>? questionsAnswered,
    Expression<int>? questionsCorrect,
    Expression<int>? firstTryCorrectMc,
    Expression<int>? firstTryCorrectKeypad,
    Expression<DateTime>? lastUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playerId != null) 'player_id': playerId,
      if (conceptId != null) 'concept_id': conceptId,
      if (proficiency != null) 'proficiency': proficiency,
      if (questionsAnswered != null) 'questions_answered': questionsAnswered,
      if (questionsCorrect != null) 'questions_correct': questionsCorrect,
      if (firstTryCorrectMc != null) 'first_try_correct_mc': firstTryCorrectMc,
      if (firstTryCorrectKeypad != null)
        'first_try_correct_keypad': firstTryCorrectKeypad,
      if (lastUpdatedAt != null) 'last_updated_at': lastUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConceptProficienciesCompanion copyWith({
    Value<int>? playerId,
    Value<String>? conceptId,
    Value<double>? proficiency,
    Value<int>? questionsAnswered,
    Value<int>? questionsCorrect,
    Value<int>? firstTryCorrectMc,
    Value<int>? firstTryCorrectKeypad,
    Value<DateTime>? lastUpdatedAt,
    Value<int>? rowid,
  }) {
    return ConceptProficienciesCompanion(
      playerId: playerId ?? this.playerId,
      conceptId: conceptId ?? this.conceptId,
      proficiency: proficiency ?? this.proficiency,
      questionsAnswered: questionsAnswered ?? this.questionsAnswered,
      questionsCorrect: questionsCorrect ?? this.questionsCorrect,
      firstTryCorrectMc: firstTryCorrectMc ?? this.firstTryCorrectMc,
      firstTryCorrectKeypad:
          firstTryCorrectKeypad ?? this.firstTryCorrectKeypad,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (proficiency.present) {
      map['proficiency'] = Variable<double>(proficiency.value);
    }
    if (questionsAnswered.present) {
      map['questions_answered'] = Variable<int>(questionsAnswered.value);
    }
    if (questionsCorrect.present) {
      map['questions_correct'] = Variable<int>(questionsCorrect.value);
    }
    if (firstTryCorrectMc.present) {
      map['first_try_correct_mc'] = Variable<int>(firstTryCorrectMc.value);
    }
    if (firstTryCorrectKeypad.present) {
      map['first_try_correct_keypad'] = Variable<int>(
        firstTryCorrectKeypad.value,
      );
    }
    if (lastUpdatedAt.present) {
      map['last_updated_at'] = Variable<DateTime>(lastUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConceptProficienciesCompanion(')
          ..write('playerId: $playerId, ')
          ..write('conceptId: $conceptId, ')
          ..write('proficiency: $proficiency, ')
          ..write('questionsAnswered: $questionsAnswered, ')
          ..write('questionsCorrect: $questionsCorrect, ')
          ..write('firstTryCorrectMc: $firstTryCorrectMc, ')
          ..write('firstTryCorrectKeypad: $firstTryCorrectKeypad, ')
          ..write('lastUpdatedAt: $lastUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IntroducedConceptsTable extends IntroducedConcepts
    with TableInfo<$IntroducedConceptsTable, IntroducedConcept> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntroducedConceptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id)',
    ),
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _introducedAtMeta = const VerificationMeta(
    'introducedAt',
  );
  @override
  late final GeneratedColumn<DateTime> introducedAt = GeneratedColumn<DateTime>(
    'introduced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [playerId, conceptId, introducedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'introduced_concepts';
  @override
  VerificationContext validateIntegrity(
    Insertable<IntroducedConcept> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('introduced_at')) {
      context.handle(
        _introducedAtMeta,
        introducedAt.isAcceptableOrUnknown(
          data['introduced_at']!,
          _introducedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_introducedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playerId, conceptId};
  @override
  IntroducedConcept map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IntroducedConcept(
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      introducedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}introduced_at'],
      )!,
    );
  }

  @override
  $IntroducedConceptsTable createAlias(String alias) {
    return $IntroducedConceptsTable(attachedDatabase, alias);
  }
}

class IntroducedConcept extends DataClass
    implements Insertable<IntroducedConcept> {
  final int playerId;
  final String conceptId;
  final DateTime introducedAt;
  const IntroducedConcept({
    required this.playerId,
    required this.conceptId,
    required this.introducedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['player_id'] = Variable<int>(playerId);
    map['concept_id'] = Variable<String>(conceptId);
    map['introduced_at'] = Variable<DateTime>(introducedAt);
    return map;
  }

  IntroducedConceptsCompanion toCompanion(bool nullToAbsent) {
    return IntroducedConceptsCompanion(
      playerId: Value(playerId),
      conceptId: Value(conceptId),
      introducedAt: Value(introducedAt),
    );
  }

  factory IntroducedConcept.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IntroducedConcept(
      playerId: serializer.fromJson<int>(json['playerId']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
      introducedAt: serializer.fromJson<DateTime>(json['introducedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playerId': serializer.toJson<int>(playerId),
      'conceptId': serializer.toJson<String>(conceptId),
      'introducedAt': serializer.toJson<DateTime>(introducedAt),
    };
  }

  IntroducedConcept copyWith({
    int? playerId,
    String? conceptId,
    DateTime? introducedAt,
  }) => IntroducedConcept(
    playerId: playerId ?? this.playerId,
    conceptId: conceptId ?? this.conceptId,
    introducedAt: introducedAt ?? this.introducedAt,
  );
  IntroducedConcept copyWithCompanion(IntroducedConceptsCompanion data) {
    return IntroducedConcept(
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      introducedAt: data.introducedAt.present
          ? data.introducedAt.value
          : this.introducedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IntroducedConcept(')
          ..write('playerId: $playerId, ')
          ..write('conceptId: $conceptId, ')
          ..write('introducedAt: $introducedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(playerId, conceptId, introducedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IntroducedConcept &&
          other.playerId == this.playerId &&
          other.conceptId == this.conceptId &&
          other.introducedAt == this.introducedAt);
}

class IntroducedConceptsCompanion extends UpdateCompanion<IntroducedConcept> {
  final Value<int> playerId;
  final Value<String> conceptId;
  final Value<DateTime> introducedAt;
  final Value<int> rowid;
  const IntroducedConceptsCompanion({
    this.playerId = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.introducedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IntroducedConceptsCompanion.insert({
    required int playerId,
    required String conceptId,
    required DateTime introducedAt,
    this.rowid = const Value.absent(),
  }) : playerId = Value(playerId),
       conceptId = Value(conceptId),
       introducedAt = Value(introducedAt);
  static Insertable<IntroducedConcept> custom({
    Expression<int>? playerId,
    Expression<String>? conceptId,
    Expression<DateTime>? introducedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playerId != null) 'player_id': playerId,
      if (conceptId != null) 'concept_id': conceptId,
      if (introducedAt != null) 'introduced_at': introducedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IntroducedConceptsCompanion copyWith({
    Value<int>? playerId,
    Value<String>? conceptId,
    Value<DateTime>? introducedAt,
    Value<int>? rowid,
  }) {
    return IntroducedConceptsCompanion(
      playerId: playerId ?? this.playerId,
      conceptId: conceptId ?? this.conceptId,
      introducedAt: introducedAt ?? this.introducedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (introducedAt.present) {
      map['introduced_at'] = Variable<DateTime>(introducedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntroducedConceptsCompanion(')
          ..write('playerId: $playerId, ')
          ..write('conceptId: $conceptId, ')
          ..write('introducedAt: $introducedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConceptsTable extends Concepts
    with TableInfo<$ConceptsTable, CatalogConcept> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConceptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortLabelMeta = const VerificationMeta(
    'shortLabel',
  );
  @override
  late final GeneratedColumn<String> shortLabel = GeneratedColumn<String>(
    'short_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryGradeMeta = const VerificationMeta(
    'primaryGrade',
  );
  @override
  late final GeneratedColumn<int> primaryGrade = GeneratedColumn<int>(
    'primary_grade',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prereqIdsCsvMeta = const VerificationMeta(
    'prereqIdsCsv',
  );
  @override
  late final GeneratedColumn<String> prereqIdsCsv = GeneratedColumn<String>(
    'prereq_ids_csv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceStrategyMeta = const VerificationMeta(
    'sourceStrategy',
  );
  @override
  late final GeneratedColumn<String> sourceStrategy = GeneratedColumn<String>(
    'source_strategy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diagramRequirementMeta =
      const VerificationMeta('diagramRequirement');
  @override
  late final GeneratedColumn<String> diagramRequirement =
      GeneratedColumn<String>(
        'diagram_requirement',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _categoryRowOrderMeta = const VerificationMeta(
    'categoryRowOrder',
  );
  @override
  late final GeneratedColumn<int> categoryRowOrder = GeneratedColumn<int>(
    'category_row_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    shortLabel,
    categoryId,
    primaryGrade,
    prereqIdsCsv,
    sourceStrategy,
    diagramRequirement,
    categoryRowOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'concepts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogConcept> instance, {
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
    if (data.containsKey('short_label')) {
      context.handle(
        _shortLabelMeta,
        shortLabel.isAcceptableOrUnknown(data['short_label']!, _shortLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_shortLabelMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('primary_grade')) {
      context.handle(
        _primaryGradeMeta,
        primaryGrade.isAcceptableOrUnknown(
          data['primary_grade']!,
          _primaryGradeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryGradeMeta);
    }
    if (data.containsKey('prereq_ids_csv')) {
      context.handle(
        _prereqIdsCsvMeta,
        prereqIdsCsv.isAcceptableOrUnknown(
          data['prereq_ids_csv']!,
          _prereqIdsCsvMeta,
        ),
      );
    }
    if (data.containsKey('source_strategy')) {
      context.handle(
        _sourceStrategyMeta,
        sourceStrategy.isAcceptableOrUnknown(
          data['source_strategy']!,
          _sourceStrategyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceStrategyMeta);
    }
    if (data.containsKey('diagram_requirement')) {
      context.handle(
        _diagramRequirementMeta,
        diagramRequirement.isAcceptableOrUnknown(
          data['diagram_requirement']!,
          _diagramRequirementMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diagramRequirementMeta);
    }
    if (data.containsKey('category_row_order')) {
      context.handle(
        _categoryRowOrderMeta,
        categoryRowOrder.isAcceptableOrUnknown(
          data['category_row_order']!,
          _categoryRowOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryRowOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatalogConcept map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogConcept(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shortLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_label'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      primaryGrade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}primary_grade'],
      )!,
      prereqIdsCsv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prereq_ids_csv'],
      )!,
      sourceStrategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_strategy'],
      )!,
      diagramRequirement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagram_requirement'],
      )!,
      categoryRowOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_row_order'],
      )!,
    );
  }

  @override
  $ConceptsTable createAlias(String alias) {
    return $ConceptsTable(attachedDatabase, alias);
  }
}

class CatalogConcept extends DataClass implements Insertable<CatalogConcept> {
  final String id;
  final String name;
  final String shortLabel;
  final String categoryId;
  final int primaryGrade;

  /// Comma-separated list of prereq concept IDs. Empty string = root node.
  final String prereqIdsCsv;
  final String sourceStrategy;
  final String diagramRequirement;
  final int categoryRowOrder;
  const CatalogConcept({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.categoryId,
    required this.primaryGrade,
    required this.prereqIdsCsv,
    required this.sourceStrategy,
    required this.diagramRequirement,
    required this.categoryRowOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['short_label'] = Variable<String>(shortLabel);
    map['category_id'] = Variable<String>(categoryId);
    map['primary_grade'] = Variable<int>(primaryGrade);
    map['prereq_ids_csv'] = Variable<String>(prereqIdsCsv);
    map['source_strategy'] = Variable<String>(sourceStrategy);
    map['diagram_requirement'] = Variable<String>(diagramRequirement);
    map['category_row_order'] = Variable<int>(categoryRowOrder);
    return map;
  }

  ConceptsCompanion toCompanion(bool nullToAbsent) {
    return ConceptsCompanion(
      id: Value(id),
      name: Value(name),
      shortLabel: Value(shortLabel),
      categoryId: Value(categoryId),
      primaryGrade: Value(primaryGrade),
      prereqIdsCsv: Value(prereqIdsCsv),
      sourceStrategy: Value(sourceStrategy),
      diagramRequirement: Value(diagramRequirement),
      categoryRowOrder: Value(categoryRowOrder),
    );
  }

  factory CatalogConcept.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogConcept(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      shortLabel: serializer.fromJson<String>(json['shortLabel']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      primaryGrade: serializer.fromJson<int>(json['primaryGrade']),
      prereqIdsCsv: serializer.fromJson<String>(json['prereqIdsCsv']),
      sourceStrategy: serializer.fromJson<String>(json['sourceStrategy']),
      diagramRequirement: serializer.fromJson<String>(
        json['diagramRequirement'],
      ),
      categoryRowOrder: serializer.fromJson<int>(json['categoryRowOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'shortLabel': serializer.toJson<String>(shortLabel),
      'categoryId': serializer.toJson<String>(categoryId),
      'primaryGrade': serializer.toJson<int>(primaryGrade),
      'prereqIdsCsv': serializer.toJson<String>(prereqIdsCsv),
      'sourceStrategy': serializer.toJson<String>(sourceStrategy),
      'diagramRequirement': serializer.toJson<String>(diagramRequirement),
      'categoryRowOrder': serializer.toJson<int>(categoryRowOrder),
    };
  }

  CatalogConcept copyWith({
    String? id,
    String? name,
    String? shortLabel,
    String? categoryId,
    int? primaryGrade,
    String? prereqIdsCsv,
    String? sourceStrategy,
    String? diagramRequirement,
    int? categoryRowOrder,
  }) => CatalogConcept(
    id: id ?? this.id,
    name: name ?? this.name,
    shortLabel: shortLabel ?? this.shortLabel,
    categoryId: categoryId ?? this.categoryId,
    primaryGrade: primaryGrade ?? this.primaryGrade,
    prereqIdsCsv: prereqIdsCsv ?? this.prereqIdsCsv,
    sourceStrategy: sourceStrategy ?? this.sourceStrategy,
    diagramRequirement: diagramRequirement ?? this.diagramRequirement,
    categoryRowOrder: categoryRowOrder ?? this.categoryRowOrder,
  );
  CatalogConcept copyWithCompanion(ConceptsCompanion data) {
    return CatalogConcept(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      shortLabel: data.shortLabel.present
          ? data.shortLabel.value
          : this.shortLabel,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      primaryGrade: data.primaryGrade.present
          ? data.primaryGrade.value
          : this.primaryGrade,
      prereqIdsCsv: data.prereqIdsCsv.present
          ? data.prereqIdsCsv.value
          : this.prereqIdsCsv,
      sourceStrategy: data.sourceStrategy.present
          ? data.sourceStrategy.value
          : this.sourceStrategy,
      diagramRequirement: data.diagramRequirement.present
          ? data.diagramRequirement.value
          : this.diagramRequirement,
      categoryRowOrder: data.categoryRowOrder.present
          ? data.categoryRowOrder.value
          : this.categoryRowOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogConcept(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortLabel: $shortLabel, ')
          ..write('categoryId: $categoryId, ')
          ..write('primaryGrade: $primaryGrade, ')
          ..write('prereqIdsCsv: $prereqIdsCsv, ')
          ..write('sourceStrategy: $sourceStrategy, ')
          ..write('diagramRequirement: $diagramRequirement, ')
          ..write('categoryRowOrder: $categoryRowOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    shortLabel,
    categoryId,
    primaryGrade,
    prereqIdsCsv,
    sourceStrategy,
    diagramRequirement,
    categoryRowOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogConcept &&
          other.id == this.id &&
          other.name == this.name &&
          other.shortLabel == this.shortLabel &&
          other.categoryId == this.categoryId &&
          other.primaryGrade == this.primaryGrade &&
          other.prereqIdsCsv == this.prereqIdsCsv &&
          other.sourceStrategy == this.sourceStrategy &&
          other.diagramRequirement == this.diagramRequirement &&
          other.categoryRowOrder == this.categoryRowOrder);
}

class ConceptsCompanion extends UpdateCompanion<CatalogConcept> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> shortLabel;
  final Value<String> categoryId;
  final Value<int> primaryGrade;
  final Value<String> prereqIdsCsv;
  final Value<String> sourceStrategy;
  final Value<String> diagramRequirement;
  final Value<int> categoryRowOrder;
  final Value<int> rowid;
  const ConceptsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.shortLabel = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.primaryGrade = const Value.absent(),
    this.prereqIdsCsv = const Value.absent(),
    this.sourceStrategy = const Value.absent(),
    this.diagramRequirement = const Value.absent(),
    this.categoryRowOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConceptsCompanion.insert({
    required String id,
    required String name,
    required String shortLabel,
    required String categoryId,
    required int primaryGrade,
    this.prereqIdsCsv = const Value.absent(),
    required String sourceStrategy,
    required String diagramRequirement,
    required int categoryRowOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       shortLabel = Value(shortLabel),
       categoryId = Value(categoryId),
       primaryGrade = Value(primaryGrade),
       sourceStrategy = Value(sourceStrategy),
       diagramRequirement = Value(diagramRequirement),
       categoryRowOrder = Value(categoryRowOrder);
  static Insertable<CatalogConcept> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? shortLabel,
    Expression<String>? categoryId,
    Expression<int>? primaryGrade,
    Expression<String>? prereqIdsCsv,
    Expression<String>? sourceStrategy,
    Expression<String>? diagramRequirement,
    Expression<int>? categoryRowOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (shortLabel != null) 'short_label': shortLabel,
      if (categoryId != null) 'category_id': categoryId,
      if (primaryGrade != null) 'primary_grade': primaryGrade,
      if (prereqIdsCsv != null) 'prereq_ids_csv': prereqIdsCsv,
      if (sourceStrategy != null) 'source_strategy': sourceStrategy,
      if (diagramRequirement != null) 'diagram_requirement': diagramRequirement,
      if (categoryRowOrder != null) 'category_row_order': categoryRowOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConceptsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? shortLabel,
    Value<String>? categoryId,
    Value<int>? primaryGrade,
    Value<String>? prereqIdsCsv,
    Value<String>? sourceStrategy,
    Value<String>? diagramRequirement,
    Value<int>? categoryRowOrder,
    Value<int>? rowid,
  }) {
    return ConceptsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      shortLabel: shortLabel ?? this.shortLabel,
      categoryId: categoryId ?? this.categoryId,
      primaryGrade: primaryGrade ?? this.primaryGrade,
      prereqIdsCsv: prereqIdsCsv ?? this.prereqIdsCsv,
      sourceStrategy: sourceStrategy ?? this.sourceStrategy,
      diagramRequirement: diagramRequirement ?? this.diagramRequirement,
      categoryRowOrder: categoryRowOrder ?? this.categoryRowOrder,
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
    if (shortLabel.present) {
      map['short_label'] = Variable<String>(shortLabel.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (primaryGrade.present) {
      map['primary_grade'] = Variable<int>(primaryGrade.value);
    }
    if (prereqIdsCsv.present) {
      map['prereq_ids_csv'] = Variable<String>(prereqIdsCsv.value);
    }
    if (sourceStrategy.present) {
      map['source_strategy'] = Variable<String>(sourceStrategy.value);
    }
    if (diagramRequirement.present) {
      map['diagram_requirement'] = Variable<String>(diagramRequirement.value);
    }
    if (categoryRowOrder.present) {
      map['category_row_order'] = Variable<int>(categoryRowOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConceptsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortLabel: $shortLabel, ')
          ..write('categoryId: $categoryId, ')
          ..write('primaryGrade: $primaryGrade, ')
          ..write('prereqIdsCsv: $prereqIdsCsv, ')
          ..write('sourceStrategy: $sourceStrategy, ')
          ..write('diagramRequirement: $diagramRequirement, ')
          ..write('categoryRowOrder: $categoryRowOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DatasetQuestionsTable extends DatasetQuestions
    with TableInfo<$DatasetQuestionsTable, DatasetQuestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DatasetQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswerMeta = const VerificationMeta(
    'correctAnswer',
  );
  @override
  late final GeneratedColumn<String> correctAnswer = GeneratedColumn<String>(
    'correct_answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distractorsJsonMeta = const VerificationMeta(
    'distractorsJson',
  );
  @override
  late final GeneratedColumn<String> distractorsJson = GeneratedColumn<String>(
    'distractors_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationJsonMeta = const VerificationMeta(
    'explanationJson',
  );
  @override
  late final GeneratedColumn<String> explanationJson = GeneratedColumn<String>(
    'explanation_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceModuleMeta = const VerificationMeta(
    'sourceModule',
  );
  @override
  late final GeneratedColumn<String> sourceModule = GeneratedColumn<String>(
    'source_module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  @override
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerFormatMeta = const VerificationMeta(
    'answerFormat',
  );
  @override
  late final GeneratedColumn<String> answerFormat = GeneratedColumn<String>(
    'answer_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('integer'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conceptId,
    prompt,
    correctAnswer,
    distractorsJson,
    explanationJson,
    source,
    sourceModule,
    license,
    answerFormat,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dataset_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DatasetQuestionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('correct_answer')) {
      context.handle(
        _correctAnswerMeta,
        correctAnswer.isAcceptableOrUnknown(
          data['correct_answer']!,
          _correctAnswerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAnswerMeta);
    }
    if (data.containsKey('distractors_json')) {
      context.handle(
        _distractorsJsonMeta,
        distractorsJson.isAcceptableOrUnknown(
          data['distractors_json']!,
          _distractorsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distractorsJsonMeta);
    }
    if (data.containsKey('explanation_json')) {
      context.handle(
        _explanationJsonMeta,
        explanationJson.isAcceptableOrUnknown(
          data['explanation_json']!,
          _explanationJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationJsonMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_module')) {
      context.handle(
        _sourceModuleMeta,
        sourceModule.isAcceptableOrUnknown(
          data['source_module']!,
          _sourceModuleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceModuleMeta);
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('answer_format')) {
      context.handle(
        _answerFormatMeta,
        answerFormat.isAcceptableOrUnknown(
          data['answer_format']!,
          _answerFormatMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DatasetQuestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DatasetQuestionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      correctAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_answer'],
      )!,
      distractorsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}distractors_json'],
      )!,
      explanationJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_json'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceModule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_module'],
      )!,
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      answerFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_format'],
      )!,
    );
  }

  @override
  $DatasetQuestionsTable createAlias(String alias) {
    return $DatasetQuestionsTable(attachedDatabase, alias);
  }
}

class DatasetQuestionRow extends DataClass
    implements Insertable<DatasetQuestionRow> {
  final String id;
  final String conceptId;
  final String prompt;
  final String correctAnswer;

  /// JSON-encoded `List<String>` of exactly three wrong answers.
  final String distractorsJson;

  /// JSON-encoded `List<String>` of 1–4 explanation lines.
  final String explanationJson;
  final String source;
  final String sourceModule;
  final String license;

  /// `AnswerFormat` enum name (e.g. `"integer"`, `"commaList"`). Carried
  /// into `DatasetQuestion.answerFormat` (and thence into the runtime
  /// `GeneratedQuestion`) at read time.
  final String answerFormat;
  const DatasetQuestionRow({
    required this.id,
    required this.conceptId,
    required this.prompt,
    required this.correctAnswer,
    required this.distractorsJson,
    required this.explanationJson,
    required this.source,
    required this.sourceModule,
    required this.license,
    required this.answerFormat,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['concept_id'] = Variable<String>(conceptId);
    map['prompt'] = Variable<String>(prompt);
    map['correct_answer'] = Variable<String>(correctAnswer);
    map['distractors_json'] = Variable<String>(distractorsJson);
    map['explanation_json'] = Variable<String>(explanationJson);
    map['source'] = Variable<String>(source);
    map['source_module'] = Variable<String>(sourceModule);
    map['license'] = Variable<String>(license);
    map['answer_format'] = Variable<String>(answerFormat);
    return map;
  }

  DatasetQuestionsCompanion toCompanion(bool nullToAbsent) {
    return DatasetQuestionsCompanion(
      id: Value(id),
      conceptId: Value(conceptId),
      prompt: Value(prompt),
      correctAnswer: Value(correctAnswer),
      distractorsJson: Value(distractorsJson),
      explanationJson: Value(explanationJson),
      source: Value(source),
      sourceModule: Value(sourceModule),
      license: Value(license),
      answerFormat: Value(answerFormat),
    );
  }

  factory DatasetQuestionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DatasetQuestionRow(
      id: serializer.fromJson<String>(json['id']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
      prompt: serializer.fromJson<String>(json['prompt']),
      correctAnswer: serializer.fromJson<String>(json['correctAnswer']),
      distractorsJson: serializer.fromJson<String>(json['distractorsJson']),
      explanationJson: serializer.fromJson<String>(json['explanationJson']),
      source: serializer.fromJson<String>(json['source']),
      sourceModule: serializer.fromJson<String>(json['sourceModule']),
      license: serializer.fromJson<String>(json['license']),
      answerFormat: serializer.fromJson<String>(json['answerFormat']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conceptId': serializer.toJson<String>(conceptId),
      'prompt': serializer.toJson<String>(prompt),
      'correctAnswer': serializer.toJson<String>(correctAnswer),
      'distractorsJson': serializer.toJson<String>(distractorsJson),
      'explanationJson': serializer.toJson<String>(explanationJson),
      'source': serializer.toJson<String>(source),
      'sourceModule': serializer.toJson<String>(sourceModule),
      'license': serializer.toJson<String>(license),
      'answerFormat': serializer.toJson<String>(answerFormat),
    };
  }

  DatasetQuestionRow copyWith({
    String? id,
    String? conceptId,
    String? prompt,
    String? correctAnswer,
    String? distractorsJson,
    String? explanationJson,
    String? source,
    String? sourceModule,
    String? license,
    String? answerFormat,
  }) => DatasetQuestionRow(
    id: id ?? this.id,
    conceptId: conceptId ?? this.conceptId,
    prompt: prompt ?? this.prompt,
    correctAnswer: correctAnswer ?? this.correctAnswer,
    distractorsJson: distractorsJson ?? this.distractorsJson,
    explanationJson: explanationJson ?? this.explanationJson,
    source: source ?? this.source,
    sourceModule: sourceModule ?? this.sourceModule,
    license: license ?? this.license,
    answerFormat: answerFormat ?? this.answerFormat,
  );
  DatasetQuestionRow copyWithCompanion(DatasetQuestionsCompanion data) {
    return DatasetQuestionRow(
      id: data.id.present ? data.id.value : this.id,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      correctAnswer: data.correctAnswer.present
          ? data.correctAnswer.value
          : this.correctAnswer,
      distractorsJson: data.distractorsJson.present
          ? data.distractorsJson.value
          : this.distractorsJson,
      explanationJson: data.explanationJson.present
          ? data.explanationJson.value
          : this.explanationJson,
      source: data.source.present ? data.source.value : this.source,
      sourceModule: data.sourceModule.present
          ? data.sourceModule.value
          : this.sourceModule,
      license: data.license.present ? data.license.value : this.license,
      answerFormat: data.answerFormat.present
          ? data.answerFormat.value
          : this.answerFormat,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DatasetQuestionRow(')
          ..write('id: $id, ')
          ..write('conceptId: $conceptId, ')
          ..write('prompt: $prompt, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('distractorsJson: $distractorsJson, ')
          ..write('explanationJson: $explanationJson, ')
          ..write('source: $source, ')
          ..write('sourceModule: $sourceModule, ')
          ..write('license: $license, ')
          ..write('answerFormat: $answerFormat')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conceptId,
    prompt,
    correctAnswer,
    distractorsJson,
    explanationJson,
    source,
    sourceModule,
    license,
    answerFormat,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatasetQuestionRow &&
          other.id == this.id &&
          other.conceptId == this.conceptId &&
          other.prompt == this.prompt &&
          other.correctAnswer == this.correctAnswer &&
          other.distractorsJson == this.distractorsJson &&
          other.explanationJson == this.explanationJson &&
          other.source == this.source &&
          other.sourceModule == this.sourceModule &&
          other.license == this.license &&
          other.answerFormat == this.answerFormat);
}

class DatasetQuestionsCompanion extends UpdateCompanion<DatasetQuestionRow> {
  final Value<String> id;
  final Value<String> conceptId;
  final Value<String> prompt;
  final Value<String> correctAnswer;
  final Value<String> distractorsJson;
  final Value<String> explanationJson;
  final Value<String> source;
  final Value<String> sourceModule;
  final Value<String> license;
  final Value<String> answerFormat;
  final Value<int> rowid;
  const DatasetQuestionsCompanion({
    this.id = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.prompt = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.distractorsJson = const Value.absent(),
    this.explanationJson = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceModule = const Value.absent(),
    this.license = const Value.absent(),
    this.answerFormat = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DatasetQuestionsCompanion.insert({
    required String id,
    required String conceptId,
    required String prompt,
    required String correctAnswer,
    required String distractorsJson,
    required String explanationJson,
    required String source,
    required String sourceModule,
    required String license,
    this.answerFormat = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conceptId = Value(conceptId),
       prompt = Value(prompt),
       correctAnswer = Value(correctAnswer),
       distractorsJson = Value(distractorsJson),
       explanationJson = Value(explanationJson),
       source = Value(source),
       sourceModule = Value(sourceModule),
       license = Value(license);
  static Insertable<DatasetQuestionRow> custom({
    Expression<String>? id,
    Expression<String>? conceptId,
    Expression<String>? prompt,
    Expression<String>? correctAnswer,
    Expression<String>? distractorsJson,
    Expression<String>? explanationJson,
    Expression<String>? source,
    Expression<String>? sourceModule,
    Expression<String>? license,
    Expression<String>? answerFormat,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conceptId != null) 'concept_id': conceptId,
      if (prompt != null) 'prompt': prompt,
      if (correctAnswer != null) 'correct_answer': correctAnswer,
      if (distractorsJson != null) 'distractors_json': distractorsJson,
      if (explanationJson != null) 'explanation_json': explanationJson,
      if (source != null) 'source': source,
      if (sourceModule != null) 'source_module': sourceModule,
      if (license != null) 'license': license,
      if (answerFormat != null) 'answer_format': answerFormat,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DatasetQuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? conceptId,
    Value<String>? prompt,
    Value<String>? correctAnswer,
    Value<String>? distractorsJson,
    Value<String>? explanationJson,
    Value<String>? source,
    Value<String>? sourceModule,
    Value<String>? license,
    Value<String>? answerFormat,
    Value<int>? rowid,
  }) {
    return DatasetQuestionsCompanion(
      id: id ?? this.id,
      conceptId: conceptId ?? this.conceptId,
      prompt: prompt ?? this.prompt,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      distractorsJson: distractorsJson ?? this.distractorsJson,
      explanationJson: explanationJson ?? this.explanationJson,
      source: source ?? this.source,
      sourceModule: sourceModule ?? this.sourceModule,
      license: license ?? this.license,
      answerFormat: answerFormat ?? this.answerFormat,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (correctAnswer.present) {
      map['correct_answer'] = Variable<String>(correctAnswer.value);
    }
    if (distractorsJson.present) {
      map['distractors_json'] = Variable<String>(distractorsJson.value);
    }
    if (explanationJson.present) {
      map['explanation_json'] = Variable<String>(explanationJson.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceModule.present) {
      map['source_module'] = Variable<String>(sourceModule.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (answerFormat.present) {
      map['answer_format'] = Variable<String>(answerFormat.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DatasetQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('conceptId: $conceptId, ')
          ..write('prompt: $prompt, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('distractorsJson: $distractorsJson, ')
          ..write('explanationJson: $explanationJson, ')
          ..write('source: $source, ')
          ..write('sourceModule: $sourceModule, ')
          ..write('license: $license, ')
          ..write('answerFormat: $answerFormat, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CitiesTable extends Cities with TableInfo<$CitiesTable, City> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id)',
    ),
  );
  static const VerificationMeta _cityMapIdMeta = const VerificationMeta(
    'cityMapId',
  );
  @override
  late final GeneratedColumn<String> cityMapId = GeneratedColumn<String>(
    'city_map_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _populationMeta = const VerificationMeta(
    'population',
  );
  @override
  late final GeneratedColumn<int> population = GeneratedColumn<int>(
    'population',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playerId,
    cityMapId,
    population,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cities';
  @override
  VerificationContext validateIntegrity(
    Insertable<City> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('city_map_id')) {
      context.handle(
        _cityMapIdMeta,
        cityMapId.isAcceptableOrUnknown(data['city_map_id']!, _cityMapIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cityMapIdMeta);
    }
    if (data.containsKey('population')) {
      context.handle(
        _populationMeta,
        population.isAcceptableOrUnknown(data['population']!, _populationMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  City map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return City(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      cityMapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_map_id'],
      )!,
      population: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}population'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CitiesTable createAlias(String alias) {
    return $CitiesTable(attachedDatabase, alias);
  }
}

class City extends DataClass implements Insertable<City> {
  final int id;
  final int playerId;
  final String cityMapId;
  final int population;
  final DateTime createdAt;
  const City({
    required this.id,
    required this.playerId,
    required this.cityMapId,
    required this.population,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['player_id'] = Variable<int>(playerId);
    map['city_map_id'] = Variable<String>(cityMapId);
    map['population'] = Variable<int>(population);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CitiesCompanion toCompanion(bool nullToAbsent) {
    return CitiesCompanion(
      id: Value(id),
      playerId: Value(playerId),
      cityMapId: Value(cityMapId),
      population: Value(population),
      createdAt: Value(createdAt),
    );
  }

  factory City.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return City(
      id: serializer.fromJson<int>(json['id']),
      playerId: serializer.fromJson<int>(json['playerId']),
      cityMapId: serializer.fromJson<String>(json['cityMapId']),
      population: serializer.fromJson<int>(json['population']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playerId': serializer.toJson<int>(playerId),
      'cityMapId': serializer.toJson<String>(cityMapId),
      'population': serializer.toJson<int>(population),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  City copyWith({
    int? id,
    int? playerId,
    String? cityMapId,
    int? population,
    DateTime? createdAt,
  }) => City(
    id: id ?? this.id,
    playerId: playerId ?? this.playerId,
    cityMapId: cityMapId ?? this.cityMapId,
    population: population ?? this.population,
    createdAt: createdAt ?? this.createdAt,
  );
  City copyWithCompanion(CitiesCompanion data) {
    return City(
      id: data.id.present ? data.id.value : this.id,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      cityMapId: data.cityMapId.present ? data.cityMapId.value : this.cityMapId,
      population: data.population.present
          ? data.population.value
          : this.population,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('City(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('cityMapId: $cityMapId, ')
          ..write('population: $population, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, playerId, cityMapId, population, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is City &&
          other.id == this.id &&
          other.playerId == this.playerId &&
          other.cityMapId == this.cityMapId &&
          other.population == this.population &&
          other.createdAt == this.createdAt);
}

class CitiesCompanion extends UpdateCompanion<City> {
  final Value<int> id;
  final Value<int> playerId;
  final Value<String> cityMapId;
  final Value<int> population;
  final Value<DateTime> createdAt;
  const CitiesCompanion({
    this.id = const Value.absent(),
    this.playerId = const Value.absent(),
    this.cityMapId = const Value.absent(),
    this.population = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CitiesCompanion.insert({
    this.id = const Value.absent(),
    required int playerId,
    required String cityMapId,
    this.population = const Value.absent(),
    required DateTime createdAt,
  }) : playerId = Value(playerId),
       cityMapId = Value(cityMapId),
       createdAt = Value(createdAt);
  static Insertable<City> custom({
    Expression<int>? id,
    Expression<int>? playerId,
    Expression<String>? cityMapId,
    Expression<int>? population,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playerId != null) 'player_id': playerId,
      if (cityMapId != null) 'city_map_id': cityMapId,
      if (population != null) 'population': population,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CitiesCompanion copyWith({
    Value<int>? id,
    Value<int>? playerId,
    Value<String>? cityMapId,
    Value<int>? population,
    Value<DateTime>? createdAt,
  }) {
    return CitiesCompanion(
      id: id ?? this.id,
      playerId: playerId ?? this.playerId,
      cityMapId: cityMapId ?? this.cityMapId,
      population: population ?? this.population,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (cityMapId.present) {
      map['city_map_id'] = Variable<String>(cityMapId.value);
    }
    if (population.present) {
      map['population'] = Variable<int>(population.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CitiesCompanion(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('cityMapId: $cityMapId, ')
          ..write('population: $population, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $OwnedLandBlocksTable extends OwnedLandBlocks
    with TableInfo<$OwnedLandBlocksTable, OwnedLandBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnedLandBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cityIdMeta = const VerificationMeta('cityId');
  @override
  late final GeneratedColumn<int> cityId = GeneratedColumn<int>(
    'city_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cities (id)',
    ),
  );
  static const VerificationMeta _blockXMeta = const VerificationMeta('blockX');
  @override
  late final GeneratedColumn<int> blockX = GeneratedColumn<int>(
    'block_x',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockYMeta = const VerificationMeta('blockY');
  @override
  late final GeneratedColumn<int> blockY = GeneratedColumn<int>(
    'block_y',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cityId, blockX, blockY];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owned_land_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnedLandBlock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('city_id')) {
      context.handle(
        _cityIdMeta,
        cityId.isAcceptableOrUnknown(data['city_id']!, _cityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cityIdMeta);
    }
    if (data.containsKey('block_x')) {
      context.handle(
        _blockXMeta,
        blockX.isAcceptableOrUnknown(data['block_x']!, _blockXMeta),
      );
    } else if (isInserting) {
      context.missing(_blockXMeta);
    }
    if (data.containsKey('block_y')) {
      context.handle(
        _blockYMeta,
        blockY.isAcceptableOrUnknown(data['block_y']!, _blockYMeta),
      );
    } else if (isInserting) {
      context.missing(_blockYMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cityId, blockX, blockY};
  @override
  OwnedLandBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnedLandBlock(
      cityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}city_id'],
      )!,
      blockX: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}block_x'],
      )!,
      blockY: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}block_y'],
      )!,
    );
  }

  @override
  $OwnedLandBlocksTable createAlias(String alias) {
    return $OwnedLandBlocksTable(attachedDatabase, alias);
  }
}

class OwnedLandBlock extends DataClass implements Insertable<OwnedLandBlock> {
  final int cityId;
  final int blockX;
  final int blockY;
  const OwnedLandBlock({
    required this.cityId,
    required this.blockX,
    required this.blockY,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['city_id'] = Variable<int>(cityId);
    map['block_x'] = Variable<int>(blockX);
    map['block_y'] = Variable<int>(blockY);
    return map;
  }

  OwnedLandBlocksCompanion toCompanion(bool nullToAbsent) {
    return OwnedLandBlocksCompanion(
      cityId: Value(cityId),
      blockX: Value(blockX),
      blockY: Value(blockY),
    );
  }

  factory OwnedLandBlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnedLandBlock(
      cityId: serializer.fromJson<int>(json['cityId']),
      blockX: serializer.fromJson<int>(json['blockX']),
      blockY: serializer.fromJson<int>(json['blockY']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cityId': serializer.toJson<int>(cityId),
      'blockX': serializer.toJson<int>(blockX),
      'blockY': serializer.toJson<int>(blockY),
    };
  }

  OwnedLandBlock copyWith({int? cityId, int? blockX, int? blockY}) =>
      OwnedLandBlock(
        cityId: cityId ?? this.cityId,
        blockX: blockX ?? this.blockX,
        blockY: blockY ?? this.blockY,
      );
  OwnedLandBlock copyWithCompanion(OwnedLandBlocksCompanion data) {
    return OwnedLandBlock(
      cityId: data.cityId.present ? data.cityId.value : this.cityId,
      blockX: data.blockX.present ? data.blockX.value : this.blockX,
      blockY: data.blockY.present ? data.blockY.value : this.blockY,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnedLandBlock(')
          ..write('cityId: $cityId, ')
          ..write('blockX: $blockX, ')
          ..write('blockY: $blockY')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cityId, blockX, blockY);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnedLandBlock &&
          other.cityId == this.cityId &&
          other.blockX == this.blockX &&
          other.blockY == this.blockY);
}

class OwnedLandBlocksCompanion extends UpdateCompanion<OwnedLandBlock> {
  final Value<int> cityId;
  final Value<int> blockX;
  final Value<int> blockY;
  final Value<int> rowid;
  const OwnedLandBlocksCompanion({
    this.cityId = const Value.absent(),
    this.blockX = const Value.absent(),
    this.blockY = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnedLandBlocksCompanion.insert({
    required int cityId,
    required int blockX,
    required int blockY,
    this.rowid = const Value.absent(),
  }) : cityId = Value(cityId),
       blockX = Value(blockX),
       blockY = Value(blockY);
  static Insertable<OwnedLandBlock> custom({
    Expression<int>? cityId,
    Expression<int>? blockX,
    Expression<int>? blockY,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cityId != null) 'city_id': cityId,
      if (blockX != null) 'block_x': blockX,
      if (blockY != null) 'block_y': blockY,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnedLandBlocksCompanion copyWith({
    Value<int>? cityId,
    Value<int>? blockX,
    Value<int>? blockY,
    Value<int>? rowid,
  }) {
    return OwnedLandBlocksCompanion(
      cityId: cityId ?? this.cityId,
      blockX: blockX ?? this.blockX,
      blockY: blockY ?? this.blockY,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cityId.present) {
      map['city_id'] = Variable<int>(cityId.value);
    }
    if (blockX.present) {
      map['block_x'] = Variable<int>(blockX.value);
    }
    if (blockY.present) {
      map['block_y'] = Variable<int>(blockY.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnedLandBlocksCompanion(')
          ..write('cityId: $cityId, ')
          ..write('blockX: $blockX, ')
          ..write('blockY: $blockY, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BuildingPlacementsTable extends BuildingPlacements
    with TableInfo<$BuildingPlacementsTable, BuildingPlacement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BuildingPlacementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cityIdMeta = const VerificationMeta('cityId');
  @override
  late final GeneratedColumn<int> cityId = GeneratedColumn<int>(
    'city_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cities (id)',
    ),
  );
  static const VerificationMeta _buildingTypeIdMeta = const VerificationMeta(
    'buildingTypeId',
  );
  @override
  late final GeneratedColumn<String> buildingTypeId = GeneratedColumn<String>(
    'building_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridXMeta = const VerificationMeta('gridX');
  @override
  late final GeneratedColumn<int> gridX = GeneratedColumn<int>(
    'grid_x',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridYMeta = const VerificationMeta('gridY');
  @override
  late final GeneratedColumn<int> gridY = GeneratedColumn<int>(
    'grid_y',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedAtRoundMeta = const VerificationMeta(
    'placedAtRound',
  );
  @override
  late final GeneratedColumn<int> placedAtRound = GeneratedColumn<int>(
    'placed_at_round',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cityId,
    buildingTypeId,
    gridX,
    gridY,
    placedAtRound,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'building_placements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BuildingPlacement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('city_id')) {
      context.handle(
        _cityIdMeta,
        cityId.isAcceptableOrUnknown(data['city_id']!, _cityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cityIdMeta);
    }
    if (data.containsKey('building_type_id')) {
      context.handle(
        _buildingTypeIdMeta,
        buildingTypeId.isAcceptableOrUnknown(
          data['building_type_id']!,
          _buildingTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_buildingTypeIdMeta);
    }
    if (data.containsKey('grid_x')) {
      context.handle(
        _gridXMeta,
        gridX.isAcceptableOrUnknown(data['grid_x']!, _gridXMeta),
      );
    } else if (isInserting) {
      context.missing(_gridXMeta);
    }
    if (data.containsKey('grid_y')) {
      context.handle(
        _gridYMeta,
        gridY.isAcceptableOrUnknown(data['grid_y']!, _gridYMeta),
      );
    } else if (isInserting) {
      context.missing(_gridYMeta);
    }
    if (data.containsKey('placed_at_round')) {
      context.handle(
        _placedAtRoundMeta,
        placedAtRound.isAcceptableOrUnknown(
          data['placed_at_round']!,
          _placedAtRoundMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_placedAtRoundMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BuildingPlacement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BuildingPlacement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}city_id'],
      )!,
      buildingTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_type_id'],
      )!,
      gridX: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_x'],
      )!,
      gridY: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_y'],
      )!,
      placedAtRound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}placed_at_round'],
      )!,
    );
  }

  @override
  $BuildingPlacementsTable createAlias(String alias) {
    return $BuildingPlacementsTable(attachedDatabase, alias);
  }
}

class BuildingPlacement extends DataClass
    implements Insertable<BuildingPlacement> {
  final int id;
  final int cityId;
  final String buildingTypeId;
  final int gridX;
  final int gridY;
  final int placedAtRound;
  const BuildingPlacement({
    required this.id,
    required this.cityId,
    required this.buildingTypeId,
    required this.gridX,
    required this.gridY,
    required this.placedAtRound,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['city_id'] = Variable<int>(cityId);
    map['building_type_id'] = Variable<String>(buildingTypeId);
    map['grid_x'] = Variable<int>(gridX);
    map['grid_y'] = Variable<int>(gridY);
    map['placed_at_round'] = Variable<int>(placedAtRound);
    return map;
  }

  BuildingPlacementsCompanion toCompanion(bool nullToAbsent) {
    return BuildingPlacementsCompanion(
      id: Value(id),
      cityId: Value(cityId),
      buildingTypeId: Value(buildingTypeId),
      gridX: Value(gridX),
      gridY: Value(gridY),
      placedAtRound: Value(placedAtRound),
    );
  }

  factory BuildingPlacement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BuildingPlacement(
      id: serializer.fromJson<int>(json['id']),
      cityId: serializer.fromJson<int>(json['cityId']),
      buildingTypeId: serializer.fromJson<String>(json['buildingTypeId']),
      gridX: serializer.fromJson<int>(json['gridX']),
      gridY: serializer.fromJson<int>(json['gridY']),
      placedAtRound: serializer.fromJson<int>(json['placedAtRound']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cityId': serializer.toJson<int>(cityId),
      'buildingTypeId': serializer.toJson<String>(buildingTypeId),
      'gridX': serializer.toJson<int>(gridX),
      'gridY': serializer.toJson<int>(gridY),
      'placedAtRound': serializer.toJson<int>(placedAtRound),
    };
  }

  BuildingPlacement copyWith({
    int? id,
    int? cityId,
    String? buildingTypeId,
    int? gridX,
    int? gridY,
    int? placedAtRound,
  }) => BuildingPlacement(
    id: id ?? this.id,
    cityId: cityId ?? this.cityId,
    buildingTypeId: buildingTypeId ?? this.buildingTypeId,
    gridX: gridX ?? this.gridX,
    gridY: gridY ?? this.gridY,
    placedAtRound: placedAtRound ?? this.placedAtRound,
  );
  BuildingPlacement copyWithCompanion(BuildingPlacementsCompanion data) {
    return BuildingPlacement(
      id: data.id.present ? data.id.value : this.id,
      cityId: data.cityId.present ? data.cityId.value : this.cityId,
      buildingTypeId: data.buildingTypeId.present
          ? data.buildingTypeId.value
          : this.buildingTypeId,
      gridX: data.gridX.present ? data.gridX.value : this.gridX,
      gridY: data.gridY.present ? data.gridY.value : this.gridY,
      placedAtRound: data.placedAtRound.present
          ? data.placedAtRound.value
          : this.placedAtRound,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BuildingPlacement(')
          ..write('id: $id, ')
          ..write('cityId: $cityId, ')
          ..write('buildingTypeId: $buildingTypeId, ')
          ..write('gridX: $gridX, ')
          ..write('gridY: $gridY, ')
          ..write('placedAtRound: $placedAtRound')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, cityId, buildingTypeId, gridX, gridY, placedAtRound);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BuildingPlacement &&
          other.id == this.id &&
          other.cityId == this.cityId &&
          other.buildingTypeId == this.buildingTypeId &&
          other.gridX == this.gridX &&
          other.gridY == this.gridY &&
          other.placedAtRound == this.placedAtRound);
}

class BuildingPlacementsCompanion extends UpdateCompanion<BuildingPlacement> {
  final Value<int> id;
  final Value<int> cityId;
  final Value<String> buildingTypeId;
  final Value<int> gridX;
  final Value<int> gridY;
  final Value<int> placedAtRound;
  const BuildingPlacementsCompanion({
    this.id = const Value.absent(),
    this.cityId = const Value.absent(),
    this.buildingTypeId = const Value.absent(),
    this.gridX = const Value.absent(),
    this.gridY = const Value.absent(),
    this.placedAtRound = const Value.absent(),
  });
  BuildingPlacementsCompanion.insert({
    this.id = const Value.absent(),
    required int cityId,
    required String buildingTypeId,
    required int gridX,
    required int gridY,
    required int placedAtRound,
  }) : cityId = Value(cityId),
       buildingTypeId = Value(buildingTypeId),
       gridX = Value(gridX),
       gridY = Value(gridY),
       placedAtRound = Value(placedAtRound);
  static Insertable<BuildingPlacement> custom({
    Expression<int>? id,
    Expression<int>? cityId,
    Expression<String>? buildingTypeId,
    Expression<int>? gridX,
    Expression<int>? gridY,
    Expression<int>? placedAtRound,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cityId != null) 'city_id': cityId,
      if (buildingTypeId != null) 'building_type_id': buildingTypeId,
      if (gridX != null) 'grid_x': gridX,
      if (gridY != null) 'grid_y': gridY,
      if (placedAtRound != null) 'placed_at_round': placedAtRound,
    });
  }

  BuildingPlacementsCompanion copyWith({
    Value<int>? id,
    Value<int>? cityId,
    Value<String>? buildingTypeId,
    Value<int>? gridX,
    Value<int>? gridY,
    Value<int>? placedAtRound,
  }) {
    return BuildingPlacementsCompanion(
      id: id ?? this.id,
      cityId: cityId ?? this.cityId,
      buildingTypeId: buildingTypeId ?? this.buildingTypeId,
      gridX: gridX ?? this.gridX,
      gridY: gridY ?? this.gridY,
      placedAtRound: placedAtRound ?? this.placedAtRound,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cityId.present) {
      map['city_id'] = Variable<int>(cityId.value);
    }
    if (buildingTypeId.present) {
      map['building_type_id'] = Variable<String>(buildingTypeId.value);
    }
    if (gridX.present) {
      map['grid_x'] = Variable<int>(gridX.value);
    }
    if (gridY.present) {
      map['grid_y'] = Variable<int>(gridY.value);
    }
    if (placedAtRound.present) {
      map['placed_at_round'] = Variable<int>(placedAtRound.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BuildingPlacementsCompanion(')
          ..write('id: $id, ')
          ..write('cityId: $cityId, ')
          ..write('buildingTypeId: $buildingTypeId, ')
          ..write('gridX: $gridX, ')
          ..write('gridY: $gridY, ')
          ..write('placedAtRound: $placedAtRound')
          ..write(')'))
        .toString();
  }
}

class $ConstructionSitesTable extends ConstructionSites
    with TableInfo<$ConstructionSitesTable, ConstructionSiteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConstructionSitesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cityIdMeta = const VerificationMeta('cityId');
  @override
  late final GeneratedColumn<int> cityId = GeneratedColumn<int>(
    'city_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cities (id)',
    ),
  );
  static const VerificationMeta _goalKindMeta = const VerificationMeta(
    'goalKind',
  );
  @override
  late final GeneratedColumn<String> goalKind = GeneratedColumn<String>(
    'goal_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingTypeIdMeta = const VerificationMeta(
    'buildingTypeId',
  );
  @override
  late final GeneratedColumn<String> buildingTypeId = GeneratedColumn<String>(
    'building_type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gridXMeta = const VerificationMeta('gridX');
  @override
  late final GeneratedColumn<int> gridX = GeneratedColumn<int>(
    'grid_x',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gridYMeta = const VerificationMeta('gridY');
  @override
  late final GeneratedColumn<int> gridY = GeneratedColumn<int>(
    'grid_y',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _upgradesFromPlacementIdMeta =
      const VerificationMeta('upgradesFromPlacementId');
  @override
  late final GeneratedColumn<int> upgradesFromPlacementId =
      GeneratedColumn<int>(
        'upgrades_from_placement_id',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _venuePlacementIdMeta = const VerificationMeta(
    'venuePlacementId',
  );
  @override
  late final GeneratedColumn<int> venuePlacementId = GeneratedColumn<int>(
    'venue_placement_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _blockXMeta = const VerificationMeta('blockX');
  @override
  late final GeneratedColumn<int> blockX = GeneratedColumn<int>(
    'block_x',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _blockYMeta = const VerificationMeta('blockY');
  @override
  late final GeneratedColumn<int> blockY = GeneratedColumn<int>(
    'block_y',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _landBlocksMeta = const VerificationMeta(
    'landBlocks',
  );
  @override
  late final GeneratedColumn<String> landBlocks = GeneratedColumn<String>(
    'land_blocks',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidCoinsMeta = const VerificationMeta(
    'paidCoins',
  );
  @override
  late final GeneratedColumn<int> paidCoins = GeneratedColumn<int>(
    'paid_coins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startedAtRoundMeta = const VerificationMeta(
    'startedAtRound',
  );
  @override
  late final GeneratedColumn<int> startedAtRound = GeneratedColumn<int>(
    'started_at_round',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cityId,
    goalKind,
    buildingTypeId,
    gridX,
    gridY,
    upgradesFromPlacementId,
    eventId,
    venuePlacementId,
    blockX,
    blockY,
    landBlocks,
    paidCoins,
    startedAtRound,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'construction_sites';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConstructionSiteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('city_id')) {
      context.handle(
        _cityIdMeta,
        cityId.isAcceptableOrUnknown(data['city_id']!, _cityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cityIdMeta);
    }
    if (data.containsKey('goal_kind')) {
      context.handle(
        _goalKindMeta,
        goalKind.isAcceptableOrUnknown(data['goal_kind']!, _goalKindMeta),
      );
    } else if (isInserting) {
      context.missing(_goalKindMeta);
    }
    if (data.containsKey('building_type_id')) {
      context.handle(
        _buildingTypeIdMeta,
        buildingTypeId.isAcceptableOrUnknown(
          data['building_type_id']!,
          _buildingTypeIdMeta,
        ),
      );
    }
    if (data.containsKey('grid_x')) {
      context.handle(
        _gridXMeta,
        gridX.isAcceptableOrUnknown(data['grid_x']!, _gridXMeta),
      );
    }
    if (data.containsKey('grid_y')) {
      context.handle(
        _gridYMeta,
        gridY.isAcceptableOrUnknown(data['grid_y']!, _gridYMeta),
      );
    }
    if (data.containsKey('upgrades_from_placement_id')) {
      context.handle(
        _upgradesFromPlacementIdMeta,
        upgradesFromPlacementId.isAcceptableOrUnknown(
          data['upgrades_from_placement_id']!,
          _upgradesFromPlacementIdMeta,
        ),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('venue_placement_id')) {
      context.handle(
        _venuePlacementIdMeta,
        venuePlacementId.isAcceptableOrUnknown(
          data['venue_placement_id']!,
          _venuePlacementIdMeta,
        ),
      );
    }
    if (data.containsKey('block_x')) {
      context.handle(
        _blockXMeta,
        blockX.isAcceptableOrUnknown(data['block_x']!, _blockXMeta),
      );
    }
    if (data.containsKey('block_y')) {
      context.handle(
        _blockYMeta,
        blockY.isAcceptableOrUnknown(data['block_y']!, _blockYMeta),
      );
    }
    if (data.containsKey('land_blocks')) {
      context.handle(
        _landBlocksMeta,
        landBlocks.isAcceptableOrUnknown(data['land_blocks']!, _landBlocksMeta),
      );
    }
    if (data.containsKey('paid_coins')) {
      context.handle(
        _paidCoinsMeta,
        paidCoins.isAcceptableOrUnknown(data['paid_coins']!, _paidCoinsMeta),
      );
    }
    if (data.containsKey('started_at_round')) {
      context.handle(
        _startedAtRoundMeta,
        startedAtRound.isAcceptableOrUnknown(
          data['started_at_round']!,
          _startedAtRoundMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtRoundMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConstructionSiteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConstructionSiteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}city_id'],
      )!,
      goalKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_kind'],
      )!,
      buildingTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_type_id'],
      ),
      gridX: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_x'],
      ),
      gridY: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_y'],
      ),
      upgradesFromPlacementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upgrades_from_placement_id'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      venuePlacementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}venue_placement_id'],
      ),
      blockX: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}block_x'],
      ),
      blockY: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}block_y'],
      ),
      landBlocks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}land_blocks'],
      ),
      paidCoins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_coins'],
      )!,
      startedAtRound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_round'],
      )!,
    );
  }

  @override
  $ConstructionSitesTable createAlias(String alias) {
    return $ConstructionSitesTable(attachedDatabase, alias);
  }
}

class ConstructionSiteRow extends DataClass
    implements Insertable<ConstructionSiteRow> {
  final int id;
  final int cityId;

  /// `'building'` or `'land'`.
  final String goalKind;
  final String? buildingTypeId;
  final int? gridX;
  final int? gridY;

  /// For an upgrade: the `BuildingPlacements.id` this site replaces when it
  /// opens (the old building keeps standing until then).
  final int? upgradesFromPlacementId;
  final String? eventId;
  final int? venuePlacementId;
  final int? blockX;
  final int? blockY;
  final String? landBlocks;
  final int paidCoins;

  /// The player's round clock when the site was started.
  final int startedAtRound;
  const ConstructionSiteRow({
    required this.id,
    required this.cityId,
    required this.goalKind,
    this.buildingTypeId,
    this.gridX,
    this.gridY,
    this.upgradesFromPlacementId,
    this.eventId,
    this.venuePlacementId,
    this.blockX,
    this.blockY,
    this.landBlocks,
    required this.paidCoins,
    required this.startedAtRound,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['city_id'] = Variable<int>(cityId);
    map['goal_kind'] = Variable<String>(goalKind);
    if (!nullToAbsent || buildingTypeId != null) {
      map['building_type_id'] = Variable<String>(buildingTypeId);
    }
    if (!nullToAbsent || gridX != null) {
      map['grid_x'] = Variable<int>(gridX);
    }
    if (!nullToAbsent || gridY != null) {
      map['grid_y'] = Variable<int>(gridY);
    }
    if (!nullToAbsent || upgradesFromPlacementId != null) {
      map['upgrades_from_placement_id'] = Variable<int>(
        upgradesFromPlacementId,
      );
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    if (!nullToAbsent || venuePlacementId != null) {
      map['venue_placement_id'] = Variable<int>(venuePlacementId);
    }
    if (!nullToAbsent || blockX != null) {
      map['block_x'] = Variable<int>(blockX);
    }
    if (!nullToAbsent || blockY != null) {
      map['block_y'] = Variable<int>(blockY);
    }
    if (!nullToAbsent || landBlocks != null) {
      map['land_blocks'] = Variable<String>(landBlocks);
    }
    map['paid_coins'] = Variable<int>(paidCoins);
    map['started_at_round'] = Variable<int>(startedAtRound);
    return map;
  }

  ConstructionSitesCompanion toCompanion(bool nullToAbsent) {
    return ConstructionSitesCompanion(
      id: Value(id),
      cityId: Value(cityId),
      goalKind: Value(goalKind),
      buildingTypeId: buildingTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(buildingTypeId),
      gridX: gridX == null && nullToAbsent
          ? const Value.absent()
          : Value(gridX),
      gridY: gridY == null && nullToAbsent
          ? const Value.absent()
          : Value(gridY),
      upgradesFromPlacementId: upgradesFromPlacementId == null && nullToAbsent
          ? const Value.absent()
          : Value(upgradesFromPlacementId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      venuePlacementId: venuePlacementId == null && nullToAbsent
          ? const Value.absent()
          : Value(venuePlacementId),
      blockX: blockX == null && nullToAbsent
          ? const Value.absent()
          : Value(blockX),
      blockY: blockY == null && nullToAbsent
          ? const Value.absent()
          : Value(blockY),
      landBlocks: landBlocks == null && nullToAbsent
          ? const Value.absent()
          : Value(landBlocks),
      paidCoins: Value(paidCoins),
      startedAtRound: Value(startedAtRound),
    );
  }

  factory ConstructionSiteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConstructionSiteRow(
      id: serializer.fromJson<int>(json['id']),
      cityId: serializer.fromJson<int>(json['cityId']),
      goalKind: serializer.fromJson<String>(json['goalKind']),
      buildingTypeId: serializer.fromJson<String?>(json['buildingTypeId']),
      gridX: serializer.fromJson<int?>(json['gridX']),
      gridY: serializer.fromJson<int?>(json['gridY']),
      upgradesFromPlacementId: serializer.fromJson<int?>(
        json['upgradesFromPlacementId'],
      ),
      eventId: serializer.fromJson<String?>(json['eventId']),
      venuePlacementId: serializer.fromJson<int?>(json['venuePlacementId']),
      blockX: serializer.fromJson<int?>(json['blockX']),
      blockY: serializer.fromJson<int?>(json['blockY']),
      landBlocks: serializer.fromJson<String?>(json['landBlocks']),
      paidCoins: serializer.fromJson<int>(json['paidCoins']),
      startedAtRound: serializer.fromJson<int>(json['startedAtRound']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cityId': serializer.toJson<int>(cityId),
      'goalKind': serializer.toJson<String>(goalKind),
      'buildingTypeId': serializer.toJson<String?>(buildingTypeId),
      'gridX': serializer.toJson<int?>(gridX),
      'gridY': serializer.toJson<int?>(gridY),
      'upgradesFromPlacementId': serializer.toJson<int?>(
        upgradesFromPlacementId,
      ),
      'eventId': serializer.toJson<String?>(eventId),
      'venuePlacementId': serializer.toJson<int?>(venuePlacementId),
      'blockX': serializer.toJson<int?>(blockX),
      'blockY': serializer.toJson<int?>(blockY),
      'landBlocks': serializer.toJson<String?>(landBlocks),
      'paidCoins': serializer.toJson<int>(paidCoins),
      'startedAtRound': serializer.toJson<int>(startedAtRound),
    };
  }

  ConstructionSiteRow copyWith({
    int? id,
    int? cityId,
    String? goalKind,
    Value<String?> buildingTypeId = const Value.absent(),
    Value<int?> gridX = const Value.absent(),
    Value<int?> gridY = const Value.absent(),
    Value<int?> upgradesFromPlacementId = const Value.absent(),
    Value<String?> eventId = const Value.absent(),
    Value<int?> venuePlacementId = const Value.absent(),
    Value<int?> blockX = const Value.absent(),
    Value<int?> blockY = const Value.absent(),
    Value<String?> landBlocks = const Value.absent(),
    int? paidCoins,
    int? startedAtRound,
  }) => ConstructionSiteRow(
    id: id ?? this.id,
    cityId: cityId ?? this.cityId,
    goalKind: goalKind ?? this.goalKind,
    buildingTypeId: buildingTypeId.present
        ? buildingTypeId.value
        : this.buildingTypeId,
    gridX: gridX.present ? gridX.value : this.gridX,
    gridY: gridY.present ? gridY.value : this.gridY,
    upgradesFromPlacementId: upgradesFromPlacementId.present
        ? upgradesFromPlacementId.value
        : this.upgradesFromPlacementId,
    eventId: eventId.present ? eventId.value : this.eventId,
    venuePlacementId: venuePlacementId.present
        ? venuePlacementId.value
        : this.venuePlacementId,
    blockX: blockX.present ? blockX.value : this.blockX,
    blockY: blockY.present ? blockY.value : this.blockY,
    landBlocks: landBlocks.present ? landBlocks.value : this.landBlocks,
    paidCoins: paidCoins ?? this.paidCoins,
    startedAtRound: startedAtRound ?? this.startedAtRound,
  );
  ConstructionSiteRow copyWithCompanion(ConstructionSitesCompanion data) {
    return ConstructionSiteRow(
      id: data.id.present ? data.id.value : this.id,
      cityId: data.cityId.present ? data.cityId.value : this.cityId,
      goalKind: data.goalKind.present ? data.goalKind.value : this.goalKind,
      buildingTypeId: data.buildingTypeId.present
          ? data.buildingTypeId.value
          : this.buildingTypeId,
      gridX: data.gridX.present ? data.gridX.value : this.gridX,
      gridY: data.gridY.present ? data.gridY.value : this.gridY,
      upgradesFromPlacementId: data.upgradesFromPlacementId.present
          ? data.upgradesFromPlacementId.value
          : this.upgradesFromPlacementId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      venuePlacementId: data.venuePlacementId.present
          ? data.venuePlacementId.value
          : this.venuePlacementId,
      blockX: data.blockX.present ? data.blockX.value : this.blockX,
      blockY: data.blockY.present ? data.blockY.value : this.blockY,
      landBlocks: data.landBlocks.present
          ? data.landBlocks.value
          : this.landBlocks,
      paidCoins: data.paidCoins.present ? data.paidCoins.value : this.paidCoins,
      startedAtRound: data.startedAtRound.present
          ? data.startedAtRound.value
          : this.startedAtRound,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConstructionSiteRow(')
          ..write('id: $id, ')
          ..write('cityId: $cityId, ')
          ..write('goalKind: $goalKind, ')
          ..write('buildingTypeId: $buildingTypeId, ')
          ..write('gridX: $gridX, ')
          ..write('gridY: $gridY, ')
          ..write('upgradesFromPlacementId: $upgradesFromPlacementId, ')
          ..write('eventId: $eventId, ')
          ..write('venuePlacementId: $venuePlacementId, ')
          ..write('blockX: $blockX, ')
          ..write('blockY: $blockY, ')
          ..write('landBlocks: $landBlocks, ')
          ..write('paidCoins: $paidCoins, ')
          ..write('startedAtRound: $startedAtRound')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cityId,
    goalKind,
    buildingTypeId,
    gridX,
    gridY,
    upgradesFromPlacementId,
    eventId,
    venuePlacementId,
    blockX,
    blockY,
    landBlocks,
    paidCoins,
    startedAtRound,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConstructionSiteRow &&
          other.id == this.id &&
          other.cityId == this.cityId &&
          other.goalKind == this.goalKind &&
          other.buildingTypeId == this.buildingTypeId &&
          other.gridX == this.gridX &&
          other.gridY == this.gridY &&
          other.upgradesFromPlacementId == this.upgradesFromPlacementId &&
          other.eventId == this.eventId &&
          other.venuePlacementId == this.venuePlacementId &&
          other.blockX == this.blockX &&
          other.blockY == this.blockY &&
          other.landBlocks == this.landBlocks &&
          other.paidCoins == this.paidCoins &&
          other.startedAtRound == this.startedAtRound);
}

class ConstructionSitesCompanion extends UpdateCompanion<ConstructionSiteRow> {
  final Value<int> id;
  final Value<int> cityId;
  final Value<String> goalKind;
  final Value<String?> buildingTypeId;
  final Value<int?> gridX;
  final Value<int?> gridY;
  final Value<int?> upgradesFromPlacementId;
  final Value<String?> eventId;
  final Value<int?> venuePlacementId;
  final Value<int?> blockX;
  final Value<int?> blockY;
  final Value<String?> landBlocks;
  final Value<int> paidCoins;
  final Value<int> startedAtRound;
  const ConstructionSitesCompanion({
    this.id = const Value.absent(),
    this.cityId = const Value.absent(),
    this.goalKind = const Value.absent(),
    this.buildingTypeId = const Value.absent(),
    this.gridX = const Value.absent(),
    this.gridY = const Value.absent(),
    this.upgradesFromPlacementId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.venuePlacementId = const Value.absent(),
    this.blockX = const Value.absent(),
    this.blockY = const Value.absent(),
    this.landBlocks = const Value.absent(),
    this.paidCoins = const Value.absent(),
    this.startedAtRound = const Value.absent(),
  });
  ConstructionSitesCompanion.insert({
    this.id = const Value.absent(),
    required int cityId,
    required String goalKind,
    this.buildingTypeId = const Value.absent(),
    this.gridX = const Value.absent(),
    this.gridY = const Value.absent(),
    this.upgradesFromPlacementId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.venuePlacementId = const Value.absent(),
    this.blockX = const Value.absent(),
    this.blockY = const Value.absent(),
    this.landBlocks = const Value.absent(),
    this.paidCoins = const Value.absent(),
    required int startedAtRound,
  }) : cityId = Value(cityId),
       goalKind = Value(goalKind),
       startedAtRound = Value(startedAtRound);
  static Insertable<ConstructionSiteRow> custom({
    Expression<int>? id,
    Expression<int>? cityId,
    Expression<String>? goalKind,
    Expression<String>? buildingTypeId,
    Expression<int>? gridX,
    Expression<int>? gridY,
    Expression<int>? upgradesFromPlacementId,
    Expression<String>? eventId,
    Expression<int>? venuePlacementId,
    Expression<int>? blockX,
    Expression<int>? blockY,
    Expression<String>? landBlocks,
    Expression<int>? paidCoins,
    Expression<int>? startedAtRound,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cityId != null) 'city_id': cityId,
      if (goalKind != null) 'goal_kind': goalKind,
      if (buildingTypeId != null) 'building_type_id': buildingTypeId,
      if (gridX != null) 'grid_x': gridX,
      if (gridY != null) 'grid_y': gridY,
      if (upgradesFromPlacementId != null)
        'upgrades_from_placement_id': upgradesFromPlacementId,
      if (eventId != null) 'event_id': eventId,
      if (venuePlacementId != null) 'venue_placement_id': venuePlacementId,
      if (blockX != null) 'block_x': blockX,
      if (blockY != null) 'block_y': blockY,
      if (landBlocks != null) 'land_blocks': landBlocks,
      if (paidCoins != null) 'paid_coins': paidCoins,
      if (startedAtRound != null) 'started_at_round': startedAtRound,
    });
  }

  ConstructionSitesCompanion copyWith({
    Value<int>? id,
    Value<int>? cityId,
    Value<String>? goalKind,
    Value<String?>? buildingTypeId,
    Value<int?>? gridX,
    Value<int?>? gridY,
    Value<int?>? upgradesFromPlacementId,
    Value<String?>? eventId,
    Value<int?>? venuePlacementId,
    Value<int?>? blockX,
    Value<int?>? blockY,
    Value<String?>? landBlocks,
    Value<int>? paidCoins,
    Value<int>? startedAtRound,
  }) {
    return ConstructionSitesCompanion(
      id: id ?? this.id,
      cityId: cityId ?? this.cityId,
      goalKind: goalKind ?? this.goalKind,
      buildingTypeId: buildingTypeId ?? this.buildingTypeId,
      gridX: gridX ?? this.gridX,
      gridY: gridY ?? this.gridY,
      upgradesFromPlacementId:
          upgradesFromPlacementId ?? this.upgradesFromPlacementId,
      eventId: eventId ?? this.eventId,
      venuePlacementId: venuePlacementId ?? this.venuePlacementId,
      blockX: blockX ?? this.blockX,
      blockY: blockY ?? this.blockY,
      landBlocks: landBlocks ?? this.landBlocks,
      paidCoins: paidCoins ?? this.paidCoins,
      startedAtRound: startedAtRound ?? this.startedAtRound,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cityId.present) {
      map['city_id'] = Variable<int>(cityId.value);
    }
    if (goalKind.present) {
      map['goal_kind'] = Variable<String>(goalKind.value);
    }
    if (buildingTypeId.present) {
      map['building_type_id'] = Variable<String>(buildingTypeId.value);
    }
    if (gridX.present) {
      map['grid_x'] = Variable<int>(gridX.value);
    }
    if (gridY.present) {
      map['grid_y'] = Variable<int>(gridY.value);
    }
    if (upgradesFromPlacementId.present) {
      map['upgrades_from_placement_id'] = Variable<int>(
        upgradesFromPlacementId.value,
      );
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (venuePlacementId.present) {
      map['venue_placement_id'] = Variable<int>(venuePlacementId.value);
    }
    if (blockX.present) {
      map['block_x'] = Variable<int>(blockX.value);
    }
    if (blockY.present) {
      map['block_y'] = Variable<int>(blockY.value);
    }
    if (landBlocks.present) {
      map['land_blocks'] = Variable<String>(landBlocks.value);
    }
    if (paidCoins.present) {
      map['paid_coins'] = Variable<int>(paidCoins.value);
    }
    if (startedAtRound.present) {
      map['started_at_round'] = Variable<int>(startedAtRound.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConstructionSitesCompanion(')
          ..write('id: $id, ')
          ..write('cityId: $cityId, ')
          ..write('goalKind: $goalKind, ')
          ..write('buildingTypeId: $buildingTypeId, ')
          ..write('gridX: $gridX, ')
          ..write('gridY: $gridY, ')
          ..write('upgradesFromPlacementId: $upgradesFromPlacementId, ')
          ..write('eventId: $eventId, ')
          ..write('venuePlacementId: $venuePlacementId, ')
          ..write('blockX: $blockX, ')
          ..write('blockY: $blockY, ')
          ..write('landBlocks: $landBlocks, ')
          ..write('paidCoins: $paidCoins, ')
          ..write('startedAtRound: $startedAtRound')
          ..write(')'))
        .toString();
  }
}

class $DemolishedBuildingsTable extends DemolishedBuildings
    with TableInfo<$DemolishedBuildingsTable, DemolishedBuildingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemolishedBuildingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cityIdMeta = const VerificationMeta('cityId');
  @override
  late final GeneratedColumn<int> cityId = GeneratedColumn<int>(
    'city_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cities (id)',
    ),
  );
  static const VerificationMeta _placementIdMeta = const VerificationMeta(
    'placementId',
  );
  @override
  late final GeneratedColumn<int> placementId = GeneratedColumn<int>(
    'placement_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingTypeIdMeta = const VerificationMeta(
    'buildingTypeId',
  );
  @override
  late final GeneratedColumn<String> buildingTypeId = GeneratedColumn<String>(
    'building_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridXMeta = const VerificationMeta('gridX');
  @override
  late final GeneratedColumn<int> gridX = GeneratedColumn<int>(
    'grid_x',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridYMeta = const VerificationMeta('gridY');
  @override
  late final GeneratedColumn<int> gridY = GeneratedColumn<int>(
    'grid_y',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedAtRoundMeta = const VerificationMeta(
    'placedAtRound',
  );
  @override
  late final GeneratedColumn<int> placedAtRound = GeneratedColumn<int>(
    'placed_at_round',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refundMeta = const VerificationMeta('refund');
  @override
  late final GeneratedColumn<int> refund = GeneratedColumn<int>(
    'refund',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _populationMeta = const VerificationMeta(
    'population',
  );
  @override
  late final GeneratedColumn<int> population = GeneratedColumn<int>(
    'population',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cityId,
    placementId,
    buildingTypeId,
    gridX,
    gridY,
    placedAtRound,
    refund,
    population,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demolished_buildings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemolishedBuildingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('city_id')) {
      context.handle(
        _cityIdMeta,
        cityId.isAcceptableOrUnknown(data['city_id']!, _cityIdMeta),
      );
    }
    if (data.containsKey('placement_id')) {
      context.handle(
        _placementIdMeta,
        placementId.isAcceptableOrUnknown(
          data['placement_id']!,
          _placementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_placementIdMeta);
    }
    if (data.containsKey('building_type_id')) {
      context.handle(
        _buildingTypeIdMeta,
        buildingTypeId.isAcceptableOrUnknown(
          data['building_type_id']!,
          _buildingTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_buildingTypeIdMeta);
    }
    if (data.containsKey('grid_x')) {
      context.handle(
        _gridXMeta,
        gridX.isAcceptableOrUnknown(data['grid_x']!, _gridXMeta),
      );
    } else if (isInserting) {
      context.missing(_gridXMeta);
    }
    if (data.containsKey('grid_y')) {
      context.handle(
        _gridYMeta,
        gridY.isAcceptableOrUnknown(data['grid_y']!, _gridYMeta),
      );
    } else if (isInserting) {
      context.missing(_gridYMeta);
    }
    if (data.containsKey('placed_at_round')) {
      context.handle(
        _placedAtRoundMeta,
        placedAtRound.isAcceptableOrUnknown(
          data['placed_at_round']!,
          _placedAtRoundMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_placedAtRoundMeta);
    }
    if (data.containsKey('refund')) {
      context.handle(
        _refundMeta,
        refund.isAcceptableOrUnknown(data['refund']!, _refundMeta),
      );
    } else if (isInserting) {
      context.missing(_refundMeta);
    }
    if (data.containsKey('population')) {
      context.handle(
        _populationMeta,
        population.isAcceptableOrUnknown(data['population']!, _populationMeta),
      );
    } else if (isInserting) {
      context.missing(_populationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cityId};
  @override
  DemolishedBuildingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemolishedBuildingRow(
      cityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}city_id'],
      )!,
      placementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}placement_id'],
      )!,
      buildingTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_type_id'],
      )!,
      gridX: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_x'],
      )!,
      gridY: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_y'],
      )!,
      placedAtRound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}placed_at_round'],
      )!,
      refund: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refund'],
      )!,
      population: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}population'],
      )!,
    );
  }

  @override
  $DemolishedBuildingsTable createAlias(String alias) {
    return $DemolishedBuildingsTable(attachedDatabase, alias);
  }
}

class DemolishedBuildingRow extends DataClass
    implements Insertable<DemolishedBuildingRow> {
  final int cityId;

  /// The placement's own id, reused on restore: the sprite variant and the
  /// night lights hang off it. (Ids autoincrement, so it is never taken.)
  final int placementId;
  final String buildingTypeId;
  final int gridX;
  final int gridY;
  final int placedAtRound;

  /// Credit given for it, taken back on restore.
  final int refund;

  /// The city's population just before, so the residents come back too.
  final int population;
  const DemolishedBuildingRow({
    required this.cityId,
    required this.placementId,
    required this.buildingTypeId,
    required this.gridX,
    required this.gridY,
    required this.placedAtRound,
    required this.refund,
    required this.population,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['city_id'] = Variable<int>(cityId);
    map['placement_id'] = Variable<int>(placementId);
    map['building_type_id'] = Variable<String>(buildingTypeId);
    map['grid_x'] = Variable<int>(gridX);
    map['grid_y'] = Variable<int>(gridY);
    map['placed_at_round'] = Variable<int>(placedAtRound);
    map['refund'] = Variable<int>(refund);
    map['population'] = Variable<int>(population);
    return map;
  }

  DemolishedBuildingsCompanion toCompanion(bool nullToAbsent) {
    return DemolishedBuildingsCompanion(
      cityId: Value(cityId),
      placementId: Value(placementId),
      buildingTypeId: Value(buildingTypeId),
      gridX: Value(gridX),
      gridY: Value(gridY),
      placedAtRound: Value(placedAtRound),
      refund: Value(refund),
      population: Value(population),
    );
  }

  factory DemolishedBuildingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemolishedBuildingRow(
      cityId: serializer.fromJson<int>(json['cityId']),
      placementId: serializer.fromJson<int>(json['placementId']),
      buildingTypeId: serializer.fromJson<String>(json['buildingTypeId']),
      gridX: serializer.fromJson<int>(json['gridX']),
      gridY: serializer.fromJson<int>(json['gridY']),
      placedAtRound: serializer.fromJson<int>(json['placedAtRound']),
      refund: serializer.fromJson<int>(json['refund']),
      population: serializer.fromJson<int>(json['population']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cityId': serializer.toJson<int>(cityId),
      'placementId': serializer.toJson<int>(placementId),
      'buildingTypeId': serializer.toJson<String>(buildingTypeId),
      'gridX': serializer.toJson<int>(gridX),
      'gridY': serializer.toJson<int>(gridY),
      'placedAtRound': serializer.toJson<int>(placedAtRound),
      'refund': serializer.toJson<int>(refund),
      'population': serializer.toJson<int>(population),
    };
  }

  DemolishedBuildingRow copyWith({
    int? cityId,
    int? placementId,
    String? buildingTypeId,
    int? gridX,
    int? gridY,
    int? placedAtRound,
    int? refund,
    int? population,
  }) => DemolishedBuildingRow(
    cityId: cityId ?? this.cityId,
    placementId: placementId ?? this.placementId,
    buildingTypeId: buildingTypeId ?? this.buildingTypeId,
    gridX: gridX ?? this.gridX,
    gridY: gridY ?? this.gridY,
    placedAtRound: placedAtRound ?? this.placedAtRound,
    refund: refund ?? this.refund,
    population: population ?? this.population,
  );
  DemolishedBuildingRow copyWithCompanion(DemolishedBuildingsCompanion data) {
    return DemolishedBuildingRow(
      cityId: data.cityId.present ? data.cityId.value : this.cityId,
      placementId: data.placementId.present
          ? data.placementId.value
          : this.placementId,
      buildingTypeId: data.buildingTypeId.present
          ? data.buildingTypeId.value
          : this.buildingTypeId,
      gridX: data.gridX.present ? data.gridX.value : this.gridX,
      gridY: data.gridY.present ? data.gridY.value : this.gridY,
      placedAtRound: data.placedAtRound.present
          ? data.placedAtRound.value
          : this.placedAtRound,
      refund: data.refund.present ? data.refund.value : this.refund,
      population: data.population.present
          ? data.population.value
          : this.population,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemolishedBuildingRow(')
          ..write('cityId: $cityId, ')
          ..write('placementId: $placementId, ')
          ..write('buildingTypeId: $buildingTypeId, ')
          ..write('gridX: $gridX, ')
          ..write('gridY: $gridY, ')
          ..write('placedAtRound: $placedAtRound, ')
          ..write('refund: $refund, ')
          ..write('population: $population')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cityId,
    placementId,
    buildingTypeId,
    gridX,
    gridY,
    placedAtRound,
    refund,
    population,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemolishedBuildingRow &&
          other.cityId == this.cityId &&
          other.placementId == this.placementId &&
          other.buildingTypeId == this.buildingTypeId &&
          other.gridX == this.gridX &&
          other.gridY == this.gridY &&
          other.placedAtRound == this.placedAtRound &&
          other.refund == this.refund &&
          other.population == this.population);
}

class DemolishedBuildingsCompanion
    extends UpdateCompanion<DemolishedBuildingRow> {
  final Value<int> cityId;
  final Value<int> placementId;
  final Value<String> buildingTypeId;
  final Value<int> gridX;
  final Value<int> gridY;
  final Value<int> placedAtRound;
  final Value<int> refund;
  final Value<int> population;
  const DemolishedBuildingsCompanion({
    this.cityId = const Value.absent(),
    this.placementId = const Value.absent(),
    this.buildingTypeId = const Value.absent(),
    this.gridX = const Value.absent(),
    this.gridY = const Value.absent(),
    this.placedAtRound = const Value.absent(),
    this.refund = const Value.absent(),
    this.population = const Value.absent(),
  });
  DemolishedBuildingsCompanion.insert({
    this.cityId = const Value.absent(),
    required int placementId,
    required String buildingTypeId,
    required int gridX,
    required int gridY,
    required int placedAtRound,
    required int refund,
    required int population,
  }) : placementId = Value(placementId),
       buildingTypeId = Value(buildingTypeId),
       gridX = Value(gridX),
       gridY = Value(gridY),
       placedAtRound = Value(placedAtRound),
       refund = Value(refund),
       population = Value(population);
  static Insertable<DemolishedBuildingRow> custom({
    Expression<int>? cityId,
    Expression<int>? placementId,
    Expression<String>? buildingTypeId,
    Expression<int>? gridX,
    Expression<int>? gridY,
    Expression<int>? placedAtRound,
    Expression<int>? refund,
    Expression<int>? population,
  }) {
    return RawValuesInsertable({
      if (cityId != null) 'city_id': cityId,
      if (placementId != null) 'placement_id': placementId,
      if (buildingTypeId != null) 'building_type_id': buildingTypeId,
      if (gridX != null) 'grid_x': gridX,
      if (gridY != null) 'grid_y': gridY,
      if (placedAtRound != null) 'placed_at_round': placedAtRound,
      if (refund != null) 'refund': refund,
      if (population != null) 'population': population,
    });
  }

  DemolishedBuildingsCompanion copyWith({
    Value<int>? cityId,
    Value<int>? placementId,
    Value<String>? buildingTypeId,
    Value<int>? gridX,
    Value<int>? gridY,
    Value<int>? placedAtRound,
    Value<int>? refund,
    Value<int>? population,
  }) {
    return DemolishedBuildingsCompanion(
      cityId: cityId ?? this.cityId,
      placementId: placementId ?? this.placementId,
      buildingTypeId: buildingTypeId ?? this.buildingTypeId,
      gridX: gridX ?? this.gridX,
      gridY: gridY ?? this.gridY,
      placedAtRound: placedAtRound ?? this.placedAtRound,
      refund: refund ?? this.refund,
      population: population ?? this.population,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cityId.present) {
      map['city_id'] = Variable<int>(cityId.value);
    }
    if (placementId.present) {
      map['placement_id'] = Variable<int>(placementId.value);
    }
    if (buildingTypeId.present) {
      map['building_type_id'] = Variable<String>(buildingTypeId.value);
    }
    if (gridX.present) {
      map['grid_x'] = Variable<int>(gridX.value);
    }
    if (gridY.present) {
      map['grid_y'] = Variable<int>(gridY.value);
    }
    if (placedAtRound.present) {
      map['placed_at_round'] = Variable<int>(placedAtRound.value);
    }
    if (refund.present) {
      map['refund'] = Variable<int>(refund.value);
    }
    if (population.present) {
      map['population'] = Variable<int>(population.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemolishedBuildingsCompanion(')
          ..write('cityId: $cityId, ')
          ..write('placementId: $placementId, ')
          ..write('buildingTypeId: $buildingTypeId, ')
          ..write('gridX: $gridX, ')
          ..write('gridY: $gridY, ')
          ..write('placedAtRound: $placedAtRound, ')
          ..write('refund: $refund, ')
          ..write('population: $population')
          ..write(')'))
        .toString();
  }
}

class $ConceptBandMilestonesTable extends ConceptBandMilestones
    with TableInfo<$ConceptBandMilestonesTable, ConceptBandMilestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConceptBandMilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id)',
    ),
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bandIndexMeta = const VerificationMeta(
    'bandIndex',
  );
  @override
  late final GeneratedColumn<int> bandIndex = GeneratedColumn<int>(
    'band_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _awardedAtMeta = const VerificationMeta(
    'awardedAt',
  );
  @override
  late final GeneratedColumn<DateTime> awardedAt = GeneratedColumn<DateTime>(
    'awarded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    playerId,
    conceptId,
    bandIndex,
    awardedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'concept_band_milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConceptBandMilestone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('band_index')) {
      context.handle(
        _bandIndexMeta,
        bandIndex.isAcceptableOrUnknown(data['band_index']!, _bandIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_bandIndexMeta);
    }
    if (data.containsKey('awarded_at')) {
      context.handle(
        _awardedAtMeta,
        awardedAt.isAcceptableOrUnknown(data['awarded_at']!, _awardedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_awardedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playerId, conceptId, bandIndex};
  @override
  ConceptBandMilestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConceptBandMilestone(
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      bandIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}band_index'],
      )!,
      awardedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}awarded_at'],
      )!,
    );
  }

  @override
  $ConceptBandMilestonesTable createAlias(String alias) {
    return $ConceptBandMilestonesTable(attachedDatabase, alias);
  }
}

class ConceptBandMilestone extends DataClass
    implements Insertable<ConceptBandMilestone> {
  final int playerId;
  final String conceptId;
  final int bandIndex;
  final DateTime awardedAt;
  const ConceptBandMilestone({
    required this.playerId,
    required this.conceptId,
    required this.bandIndex,
    required this.awardedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['player_id'] = Variable<int>(playerId);
    map['concept_id'] = Variable<String>(conceptId);
    map['band_index'] = Variable<int>(bandIndex);
    map['awarded_at'] = Variable<DateTime>(awardedAt);
    return map;
  }

  ConceptBandMilestonesCompanion toCompanion(bool nullToAbsent) {
    return ConceptBandMilestonesCompanion(
      playerId: Value(playerId),
      conceptId: Value(conceptId),
      bandIndex: Value(bandIndex),
      awardedAt: Value(awardedAt),
    );
  }

  factory ConceptBandMilestone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConceptBandMilestone(
      playerId: serializer.fromJson<int>(json['playerId']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
      bandIndex: serializer.fromJson<int>(json['bandIndex']),
      awardedAt: serializer.fromJson<DateTime>(json['awardedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playerId': serializer.toJson<int>(playerId),
      'conceptId': serializer.toJson<String>(conceptId),
      'bandIndex': serializer.toJson<int>(bandIndex),
      'awardedAt': serializer.toJson<DateTime>(awardedAt),
    };
  }

  ConceptBandMilestone copyWith({
    int? playerId,
    String? conceptId,
    int? bandIndex,
    DateTime? awardedAt,
  }) => ConceptBandMilestone(
    playerId: playerId ?? this.playerId,
    conceptId: conceptId ?? this.conceptId,
    bandIndex: bandIndex ?? this.bandIndex,
    awardedAt: awardedAt ?? this.awardedAt,
  );
  ConceptBandMilestone copyWithCompanion(ConceptBandMilestonesCompanion data) {
    return ConceptBandMilestone(
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      bandIndex: data.bandIndex.present ? data.bandIndex.value : this.bandIndex,
      awardedAt: data.awardedAt.present ? data.awardedAt.value : this.awardedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConceptBandMilestone(')
          ..write('playerId: $playerId, ')
          ..write('conceptId: $conceptId, ')
          ..write('bandIndex: $bandIndex, ')
          ..write('awardedAt: $awardedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(playerId, conceptId, bandIndex, awardedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConceptBandMilestone &&
          other.playerId == this.playerId &&
          other.conceptId == this.conceptId &&
          other.bandIndex == this.bandIndex &&
          other.awardedAt == this.awardedAt);
}

class ConceptBandMilestonesCompanion
    extends UpdateCompanion<ConceptBandMilestone> {
  final Value<int> playerId;
  final Value<String> conceptId;
  final Value<int> bandIndex;
  final Value<DateTime> awardedAt;
  final Value<int> rowid;
  const ConceptBandMilestonesCompanion({
    this.playerId = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.bandIndex = const Value.absent(),
    this.awardedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConceptBandMilestonesCompanion.insert({
    required int playerId,
    required String conceptId,
    required int bandIndex,
    required DateTime awardedAt,
    this.rowid = const Value.absent(),
  }) : playerId = Value(playerId),
       conceptId = Value(conceptId),
       bandIndex = Value(bandIndex),
       awardedAt = Value(awardedAt);
  static Insertable<ConceptBandMilestone> custom({
    Expression<int>? playerId,
    Expression<String>? conceptId,
    Expression<int>? bandIndex,
    Expression<DateTime>? awardedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playerId != null) 'player_id': playerId,
      if (conceptId != null) 'concept_id': conceptId,
      if (bandIndex != null) 'band_index': bandIndex,
      if (awardedAt != null) 'awarded_at': awardedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConceptBandMilestonesCompanion copyWith({
    Value<int>? playerId,
    Value<String>? conceptId,
    Value<int>? bandIndex,
    Value<DateTime>? awardedAt,
    Value<int>? rowid,
  }) {
    return ConceptBandMilestonesCompanion(
      playerId: playerId ?? this.playerId,
      conceptId: conceptId ?? this.conceptId,
      bandIndex: bandIndex ?? this.bandIndex,
      awardedAt: awardedAt ?? this.awardedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (bandIndex.present) {
      map['band_index'] = Variable<int>(bandIndex.value);
    }
    if (awardedAt.present) {
      map['awarded_at'] = Variable<DateTime>(awardedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConceptBandMilestonesCompanion(')
          ..write('playerId: $playerId, ')
          ..write('conceptId: $conceptId, ')
          ..write('bandIndex: $bandIndex, ')
          ..write('awardedAt: $awardedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoryBeatStatesTable extends StoryBeatStates
    with TableInfo<$StoryBeatStatesTable, StoryBeatState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryBeatStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id)',
    ),
  );
  static const VerificationMeta _beatIdMeta = const VerificationMeta('beatId');
  @override
  late final GeneratedColumn<String> beatId = GeneratedColumn<String>(
    'beat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastFiredAtRoundMeta = const VerificationMeta(
    'lastFiredAtRound',
  );
  @override
  late final GeneratedColumn<int> lastFiredAtRound = GeneratedColumn<int>(
    'last_fired_at_round',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fireCountMeta = const VerificationMeta(
    'fireCount',
  );
  @override
  late final GeneratedColumn<int> fireCount = GeneratedColumn<int>(
    'fire_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lifetimeCoinsAtLastFireMeta =
      const VerificationMeta('lifetimeCoinsAtLastFire');
  @override
  late final GeneratedColumn<int> lifetimeCoinsAtLastFire =
      GeneratedColumn<int>(
        'lifetime_coins_at_last_fire',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ackedAtRoundMeta = const VerificationMeta(
    'ackedAtRound',
  );
  @override
  late final GeneratedColumn<int> ackedAtRound = GeneratedColumn<int>(
    'acked_at_round',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    playerId,
    beatId,
    state,
    lastFiredAtRound,
    fireCount,
    lifetimeCoinsAtLastFire,
    ackedAtRound,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_beat_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoryBeatState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('beat_id')) {
      context.handle(
        _beatIdMeta,
        beatId.isAcceptableOrUnknown(data['beat_id']!, _beatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_beatIdMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('last_fired_at_round')) {
      context.handle(
        _lastFiredAtRoundMeta,
        lastFiredAtRound.isAcceptableOrUnknown(
          data['last_fired_at_round']!,
          _lastFiredAtRoundMeta,
        ),
      );
    }
    if (data.containsKey('fire_count')) {
      context.handle(
        _fireCountMeta,
        fireCount.isAcceptableOrUnknown(data['fire_count']!, _fireCountMeta),
      );
    }
    if (data.containsKey('lifetime_coins_at_last_fire')) {
      context.handle(
        _lifetimeCoinsAtLastFireMeta,
        lifetimeCoinsAtLastFire.isAcceptableOrUnknown(
          data['lifetime_coins_at_last_fire']!,
          _lifetimeCoinsAtLastFireMeta,
        ),
      );
    }
    if (data.containsKey('acked_at_round')) {
      context.handle(
        _ackedAtRoundMeta,
        ackedAtRound.isAcceptableOrUnknown(
          data['acked_at_round']!,
          _ackedAtRoundMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playerId, beatId};
  @override
  StoryBeatState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryBeatState(
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      beatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}beat_id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      lastFiredAtRound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_fired_at_round'],
      ),
      fireCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fire_count'],
      )!,
      lifetimeCoinsAtLastFire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lifetime_coins_at_last_fire'],
      ),
      ackedAtRound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acked_at_round'],
      ),
    );
  }

  @override
  $StoryBeatStatesTable createAlias(String alias) {
    return $StoryBeatStatesTable(attachedDatabase, alias);
  }
}

class StoryBeatState extends DataClass implements Insertable<StoryBeatState> {
  final int playerId;
  final String beatId;
  final String state;
  final int? lastFiredAtRound;
  final int fireCount;

  /// Player's lifetime coins when this beat last fired — feeds the
  /// coin-spacing trigger (`minCoinsEarnedSinceLastBeat`).
  final int? lifetimeCoinsAtLastFire;

  /// Round clock at which the player read this bubble (tapped through to its
  /// full text), or null if still unread. A read bubble stays on screen for a
  /// few more rounds of math play before retiring — see the city provider's
  /// read-hide window. Reset to null whenever the beat (re-)fires.
  final int? ackedAtRound;
  const StoryBeatState({
    required this.playerId,
    required this.beatId,
    required this.state,
    this.lastFiredAtRound,
    required this.fireCount,
    this.lifetimeCoinsAtLastFire,
    this.ackedAtRound,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['player_id'] = Variable<int>(playerId);
    map['beat_id'] = Variable<String>(beatId);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || lastFiredAtRound != null) {
      map['last_fired_at_round'] = Variable<int>(lastFiredAtRound);
    }
    map['fire_count'] = Variable<int>(fireCount);
    if (!nullToAbsent || lifetimeCoinsAtLastFire != null) {
      map['lifetime_coins_at_last_fire'] = Variable<int>(
        lifetimeCoinsAtLastFire,
      );
    }
    if (!nullToAbsent || ackedAtRound != null) {
      map['acked_at_round'] = Variable<int>(ackedAtRound);
    }
    return map;
  }

  StoryBeatStatesCompanion toCompanion(bool nullToAbsent) {
    return StoryBeatStatesCompanion(
      playerId: Value(playerId),
      beatId: Value(beatId),
      state: Value(state),
      lastFiredAtRound: lastFiredAtRound == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFiredAtRound),
      fireCount: Value(fireCount),
      lifetimeCoinsAtLastFire: lifetimeCoinsAtLastFire == null && nullToAbsent
          ? const Value.absent()
          : Value(lifetimeCoinsAtLastFire),
      ackedAtRound: ackedAtRound == null && nullToAbsent
          ? const Value.absent()
          : Value(ackedAtRound),
    );
  }

  factory StoryBeatState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryBeatState(
      playerId: serializer.fromJson<int>(json['playerId']),
      beatId: serializer.fromJson<String>(json['beatId']),
      state: serializer.fromJson<String>(json['state']),
      lastFiredAtRound: serializer.fromJson<int?>(json['lastFiredAtRound']),
      fireCount: serializer.fromJson<int>(json['fireCount']),
      lifetimeCoinsAtLastFire: serializer.fromJson<int?>(
        json['lifetimeCoinsAtLastFire'],
      ),
      ackedAtRound: serializer.fromJson<int?>(json['ackedAtRound']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playerId': serializer.toJson<int>(playerId),
      'beatId': serializer.toJson<String>(beatId),
      'state': serializer.toJson<String>(state),
      'lastFiredAtRound': serializer.toJson<int?>(lastFiredAtRound),
      'fireCount': serializer.toJson<int>(fireCount),
      'lifetimeCoinsAtLastFire': serializer.toJson<int?>(
        lifetimeCoinsAtLastFire,
      ),
      'ackedAtRound': serializer.toJson<int?>(ackedAtRound),
    };
  }

  StoryBeatState copyWith({
    int? playerId,
    String? beatId,
    String? state,
    Value<int?> lastFiredAtRound = const Value.absent(),
    int? fireCount,
    Value<int?> lifetimeCoinsAtLastFire = const Value.absent(),
    Value<int?> ackedAtRound = const Value.absent(),
  }) => StoryBeatState(
    playerId: playerId ?? this.playerId,
    beatId: beatId ?? this.beatId,
    state: state ?? this.state,
    lastFiredAtRound: lastFiredAtRound.present
        ? lastFiredAtRound.value
        : this.lastFiredAtRound,
    fireCount: fireCount ?? this.fireCount,
    lifetimeCoinsAtLastFire: lifetimeCoinsAtLastFire.present
        ? lifetimeCoinsAtLastFire.value
        : this.lifetimeCoinsAtLastFire,
    ackedAtRound: ackedAtRound.present ? ackedAtRound.value : this.ackedAtRound,
  );
  StoryBeatState copyWithCompanion(StoryBeatStatesCompanion data) {
    return StoryBeatState(
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      beatId: data.beatId.present ? data.beatId.value : this.beatId,
      state: data.state.present ? data.state.value : this.state,
      lastFiredAtRound: data.lastFiredAtRound.present
          ? data.lastFiredAtRound.value
          : this.lastFiredAtRound,
      fireCount: data.fireCount.present ? data.fireCount.value : this.fireCount,
      lifetimeCoinsAtLastFire: data.lifetimeCoinsAtLastFire.present
          ? data.lifetimeCoinsAtLastFire.value
          : this.lifetimeCoinsAtLastFire,
      ackedAtRound: data.ackedAtRound.present
          ? data.ackedAtRound.value
          : this.ackedAtRound,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryBeatState(')
          ..write('playerId: $playerId, ')
          ..write('beatId: $beatId, ')
          ..write('state: $state, ')
          ..write('lastFiredAtRound: $lastFiredAtRound, ')
          ..write('fireCount: $fireCount, ')
          ..write('lifetimeCoinsAtLastFire: $lifetimeCoinsAtLastFire, ')
          ..write('ackedAtRound: $ackedAtRound')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    playerId,
    beatId,
    state,
    lastFiredAtRound,
    fireCount,
    lifetimeCoinsAtLastFire,
    ackedAtRound,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryBeatState &&
          other.playerId == this.playerId &&
          other.beatId == this.beatId &&
          other.state == this.state &&
          other.lastFiredAtRound == this.lastFiredAtRound &&
          other.fireCount == this.fireCount &&
          other.lifetimeCoinsAtLastFire == this.lifetimeCoinsAtLastFire &&
          other.ackedAtRound == this.ackedAtRound);
}

class StoryBeatStatesCompanion extends UpdateCompanion<StoryBeatState> {
  final Value<int> playerId;
  final Value<String> beatId;
  final Value<String> state;
  final Value<int?> lastFiredAtRound;
  final Value<int> fireCount;
  final Value<int?> lifetimeCoinsAtLastFire;
  final Value<int?> ackedAtRound;
  final Value<int> rowid;
  const StoryBeatStatesCompanion({
    this.playerId = const Value.absent(),
    this.beatId = const Value.absent(),
    this.state = const Value.absent(),
    this.lastFiredAtRound = const Value.absent(),
    this.fireCount = const Value.absent(),
    this.lifetimeCoinsAtLastFire = const Value.absent(),
    this.ackedAtRound = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoryBeatStatesCompanion.insert({
    required int playerId,
    required String beatId,
    required String state,
    this.lastFiredAtRound = const Value.absent(),
    this.fireCount = const Value.absent(),
    this.lifetimeCoinsAtLastFire = const Value.absent(),
    this.ackedAtRound = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : playerId = Value(playerId),
       beatId = Value(beatId),
       state = Value(state);
  static Insertable<StoryBeatState> custom({
    Expression<int>? playerId,
    Expression<String>? beatId,
    Expression<String>? state,
    Expression<int>? lastFiredAtRound,
    Expression<int>? fireCount,
    Expression<int>? lifetimeCoinsAtLastFire,
    Expression<int>? ackedAtRound,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playerId != null) 'player_id': playerId,
      if (beatId != null) 'beat_id': beatId,
      if (state != null) 'state': state,
      if (lastFiredAtRound != null) 'last_fired_at_round': lastFiredAtRound,
      if (fireCount != null) 'fire_count': fireCount,
      if (lifetimeCoinsAtLastFire != null)
        'lifetime_coins_at_last_fire': lifetimeCoinsAtLastFire,
      if (ackedAtRound != null) 'acked_at_round': ackedAtRound,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoryBeatStatesCompanion copyWith({
    Value<int>? playerId,
    Value<String>? beatId,
    Value<String>? state,
    Value<int?>? lastFiredAtRound,
    Value<int>? fireCount,
    Value<int?>? lifetimeCoinsAtLastFire,
    Value<int?>? ackedAtRound,
    Value<int>? rowid,
  }) {
    return StoryBeatStatesCompanion(
      playerId: playerId ?? this.playerId,
      beatId: beatId ?? this.beatId,
      state: state ?? this.state,
      lastFiredAtRound: lastFiredAtRound ?? this.lastFiredAtRound,
      fireCount: fireCount ?? this.fireCount,
      lifetimeCoinsAtLastFire:
          lifetimeCoinsAtLastFire ?? this.lifetimeCoinsAtLastFire,
      ackedAtRound: ackedAtRound ?? this.ackedAtRound,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (beatId.present) {
      map['beat_id'] = Variable<String>(beatId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (lastFiredAtRound.present) {
      map['last_fired_at_round'] = Variable<int>(lastFiredAtRound.value);
    }
    if (fireCount.present) {
      map['fire_count'] = Variable<int>(fireCount.value);
    }
    if (lifetimeCoinsAtLastFire.present) {
      map['lifetime_coins_at_last_fire'] = Variable<int>(
        lifetimeCoinsAtLastFire.value,
      );
    }
    if (ackedAtRound.present) {
      map['acked_at_round'] = Variable<int>(ackedAtRound.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryBeatStatesCompanion(')
          ..write('playerId: $playerId, ')
          ..write('beatId: $beatId, ')
          ..write('state: $state, ')
          ..write('lastFiredAtRound: $lastFiredAtRound, ')
          ..write('fireCount: $fireCount, ')
          ..write('lifetimeCoinsAtLastFire: $lifetimeCoinsAtLastFire, ')
          ..write('ackedAtRound: $ackedAtRound, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ttsEnabledMeta = const VerificationMeta(
    'ttsEnabled',
  );
  @override
  late final GeneratedColumn<bool> ttsEnabled = GeneratedColumn<bool>(
    'tts_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tts_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _datasetFingerprintMeta =
      const VerificationMeta('datasetFingerprint');
  @override
  late final GeneratedColumn<String> datasetFingerprint =
      GeneratedColumn<String>(
        'dataset_fingerprint',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [id, ttsEnabled, datasetFingerprint];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tts_enabled')) {
      context.handle(
        _ttsEnabledMeta,
        ttsEnabled.isAcceptableOrUnknown(data['tts_enabled']!, _ttsEnabledMeta),
      );
    }
    if (data.containsKey('dataset_fingerprint')) {
      context.handle(
        _datasetFingerprintMeta,
        datasetFingerprint.isAcceptableOrUnknown(
          data['dataset_fingerprint']!,
          _datasetFingerprintMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ttsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tts_enabled'],
      )!,
      datasetFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_fingerprint'],
      ),
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;

  /// Text-to-speech for question prompts and story beats. On by default
  /// (see prd.md accessibility goals); persists across sessions.
  final bool ttsEnabled;

  /// Fingerprint of the bundled dataset JSONs at last seed. When an app
  /// update ships changed dataset files, the mismatch triggers a
  /// drop-and-reseed of `dataset_questions` — without this, only-if-empty
  /// seeding meant every dataset fix silently no-shipped to existing
  /// installs.
  final String? datasetFingerprint;
  const AppSetting({
    required this.id,
    required this.ttsEnabled,
    this.datasetFingerprint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tts_enabled'] = Variable<bool>(ttsEnabled);
    if (!nullToAbsent || datasetFingerprint != null) {
      map['dataset_fingerprint'] = Variable<String>(datasetFingerprint);
    }
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      ttsEnabled: Value(ttsEnabled),
      datasetFingerprint: datasetFingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(datasetFingerprint),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      ttsEnabled: serializer.fromJson<bool>(json['ttsEnabled']),
      datasetFingerprint: serializer.fromJson<String?>(
        json['datasetFingerprint'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ttsEnabled': serializer.toJson<bool>(ttsEnabled),
      'datasetFingerprint': serializer.toJson<String?>(datasetFingerprint),
    };
  }

  AppSetting copyWith({
    int? id,
    bool? ttsEnabled,
    Value<String?> datasetFingerprint = const Value.absent(),
  }) => AppSetting(
    id: id ?? this.id,
    ttsEnabled: ttsEnabled ?? this.ttsEnabled,
    datasetFingerprint: datasetFingerprint.present
        ? datasetFingerprint.value
        : this.datasetFingerprint,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      ttsEnabled: data.ttsEnabled.present
          ? data.ttsEnabled.value
          : this.ttsEnabled,
      datasetFingerprint: data.datasetFingerprint.present
          ? data.datasetFingerprint.value
          : this.datasetFingerprint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('ttsEnabled: $ttsEnabled, ')
          ..write('datasetFingerprint: $datasetFingerprint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ttsEnabled, datasetFingerprint);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.ttsEnabled == this.ttsEnabled &&
          other.datasetFingerprint == this.datasetFingerprint);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<bool> ttsEnabled;
  final Value<String?> datasetFingerprint;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.ttsEnabled = const Value.absent(),
    this.datasetFingerprint = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.ttsEnabled = const Value.absent(),
    this.datasetFingerprint = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<bool>? ttsEnabled,
    Expression<String>? datasetFingerprint,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ttsEnabled != null) 'tts_enabled': ttsEnabled,
      if (datasetFingerprint != null) 'dataset_fingerprint': datasetFingerprint,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? ttsEnabled,
    Value<String?>? datasetFingerprint,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      datasetFingerprint: datasetFingerprint ?? this.datasetFingerprint,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ttsEnabled.present) {
      map['tts_enabled'] = Variable<bool>(ttsEnabled.value);
    }
    if (datasetFingerprint.present) {
      map['dataset_fingerprint'] = Variable<String>(datasetFingerprint.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('ttsEnabled: $ttsEnabled, ')
          ..write('datasetFingerprint: $datasetFingerprint')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $ConceptProficienciesTable conceptProficiencies =
      $ConceptProficienciesTable(this);
  late final $IntroducedConceptsTable introducedConcepts =
      $IntroducedConceptsTable(this);
  late final $ConceptsTable concepts = $ConceptsTable(this);
  late final $DatasetQuestionsTable datasetQuestions = $DatasetQuestionsTable(
    this,
  );
  late final $CitiesTable cities = $CitiesTable(this);
  late final $OwnedLandBlocksTable ownedLandBlocks = $OwnedLandBlocksTable(
    this,
  );
  late final $BuildingPlacementsTable buildingPlacements =
      $BuildingPlacementsTable(this);
  late final $ConstructionSitesTable constructionSites =
      $ConstructionSitesTable(this);
  late final $DemolishedBuildingsTable demolishedBuildings =
      $DemolishedBuildingsTable(this);
  late final $ConceptBandMilestonesTable conceptBandMilestones =
      $ConceptBandMilestonesTable(this);
  late final $StoryBeatStatesTable storyBeatStates = $StoryBeatStatesTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    players,
    conceptProficiencies,
    introducedConcepts,
    concepts,
    datasetQuestions,
    cities,
    ownedLandBlocks,
    buildingPlacements,
    constructionSites,
    demolishedBuildings,
    conceptBandMilestones,
    storyBeatStates,
    appSettings,
  ];
}

typedef $$PlayersTableCreateCompanionBuilder =
    PlayersCompanion Function({
      Value<int> id,
      required String name,
      required int gradeLevel,
      Value<int> lifetimeCoinsEarned,
      Value<int> creditBalance,
      Value<int> streakCount,
      Value<int> roundsPlayed,
      Value<int> guideStep,
      Value<int> guideHints,
      Value<String?> nextBuildingTypeId,
      required DateTime createdAt,
      Value<String?> avatarConfig,
    });
typedef $$PlayersTableUpdateCompanionBuilder =
    PlayersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> gradeLevel,
      Value<int> lifetimeCoinsEarned,
      Value<int> creditBalance,
      Value<int> streakCount,
      Value<int> roundsPlayed,
      Value<int> guideStep,
      Value<int> guideHints,
      Value<String?> nextBuildingTypeId,
      Value<DateTime> createdAt,
      Value<String?> avatarConfig,
    });

final class $$PlayersTableReferences
    extends BaseReferences<_$AppDatabase, $PlayersTable, Player> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $ConceptProficienciesTable,
    List<ConceptProficiency>
  >
  _conceptProficienciesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.conceptProficiencies,
        aliasName: $_aliasNameGenerator(
          db.players.id,
          db.conceptProficiencies.playerId,
        ),
      );

  $$ConceptProficienciesTableProcessedTableManager
  get conceptProficienciesRefs {
    final manager = $$ConceptProficienciesTableTableManager(
      $_db,
      $_db.conceptProficiencies,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _conceptProficienciesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IntroducedConceptsTable, List<IntroducedConcept>>
  _introducedConceptsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.introducedConcepts,
        aliasName: $_aliasNameGenerator(
          db.players.id,
          db.introducedConcepts.playerId,
        ),
      );

  $$IntroducedConceptsTableProcessedTableManager get introducedConceptsRefs {
    final manager = $$IntroducedConceptsTableTableManager(
      $_db,
      $_db.introducedConcepts,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _introducedConceptsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CitiesTable, List<City>> _citiesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cities,
    aliasName: $_aliasNameGenerator(db.players.id, db.cities.playerId),
  );

  $$CitiesTableProcessedTableManager get citiesRefs {
    final manager = $$CitiesTableTableManager(
      $_db,
      $_db.cities,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_citiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ConceptBandMilestonesTable,
    List<ConceptBandMilestone>
  >
  _conceptBandMilestonesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.conceptBandMilestones,
        aliasName: $_aliasNameGenerator(
          db.players.id,
          db.conceptBandMilestones.playerId,
        ),
      );

  $$ConceptBandMilestonesTableProcessedTableManager
  get conceptBandMilestonesRefs {
    final manager = $$ConceptBandMilestonesTableTableManager(
      $_db,
      $_db.conceptBandMilestones,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _conceptBandMilestonesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StoryBeatStatesTable, List<StoryBeatState>>
  _storyBeatStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.storyBeatStates,
    aliasName: $_aliasNameGenerator(db.players.id, db.storyBeatStates.playerId),
  );

  $$StoryBeatStatesTableProcessedTableManager get storyBeatStatesRefs {
    final manager = $$StoryBeatStatesTableTableManager(
      $_db,
      $_db.storyBeatStates,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _storyBeatStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gradeLevel => $composableBuilder(
    column: $table.gradeLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lifetimeCoinsEarned => $composableBuilder(
    column: $table.lifetimeCoinsEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditBalance => $composableBuilder(
    column: $table.creditBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakCount => $composableBuilder(
    column: $table.streakCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundsPlayed => $composableBuilder(
    column: $table.roundsPlayed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get guideStep => $composableBuilder(
    column: $table.guideStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get guideHints => $composableBuilder(
    column: $table.guideHints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextBuildingTypeId => $composableBuilder(
    column: $table.nextBuildingTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarConfig => $composableBuilder(
    column: $table.avatarConfig,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> conceptProficienciesRefs(
    Expression<bool> Function($$ConceptProficienciesTableFilterComposer f) f,
  ) {
    final $$ConceptProficienciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conceptProficiencies,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptProficienciesTableFilterComposer(
            $db: $db,
            $table: $db.conceptProficiencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> introducedConceptsRefs(
    Expression<bool> Function($$IntroducedConceptsTableFilterComposer f) f,
  ) {
    final $$IntroducedConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.introducedConcepts,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntroducedConceptsTableFilterComposer(
            $db: $db,
            $table: $db.introducedConcepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> citiesRefs(
    Expression<bool> Function($$CitiesTableFilterComposer f) f,
  ) {
    final $$CitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableFilterComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> conceptBandMilestonesRefs(
    Expression<bool> Function($$ConceptBandMilestonesTableFilterComposer f) f,
  ) {
    final $$ConceptBandMilestonesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.conceptBandMilestones,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ConceptBandMilestonesTableFilterComposer(
                $db: $db,
                $table: $db.conceptBandMilestones,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> storyBeatStatesRefs(
    Expression<bool> Function($$StoryBeatStatesTableFilterComposer f) f,
  ) {
    final $$StoryBeatStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storyBeatStates,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoryBeatStatesTableFilterComposer(
            $db: $db,
            $table: $db.storyBeatStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gradeLevel => $composableBuilder(
    column: $table.gradeLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lifetimeCoinsEarned => $composableBuilder(
    column: $table.lifetimeCoinsEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditBalance => $composableBuilder(
    column: $table.creditBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakCount => $composableBuilder(
    column: $table.streakCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundsPlayed => $composableBuilder(
    column: $table.roundsPlayed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get guideStep => $composableBuilder(
    column: $table.guideStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get guideHints => $composableBuilder(
    column: $table.guideHints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextBuildingTypeId => $composableBuilder(
    column: $table.nextBuildingTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarConfig => $composableBuilder(
    column: $table.avatarConfig,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get gradeLevel => $composableBuilder(
    column: $table.gradeLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lifetimeCoinsEarned => $composableBuilder(
    column: $table.lifetimeCoinsEarned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditBalance => $composableBuilder(
    column: $table.creditBalance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakCount => $composableBuilder(
    column: $table.streakCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get roundsPlayed => $composableBuilder(
    column: $table.roundsPlayed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get guideStep =>
      $composableBuilder(column: $table.guideStep, builder: (column) => column);

  GeneratedColumn<int> get guideHints => $composableBuilder(
    column: $table.guideHints,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextBuildingTypeId => $composableBuilder(
    column: $table.nextBuildingTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get avatarConfig => $composableBuilder(
    column: $table.avatarConfig,
    builder: (column) => column,
  );

  Expression<T> conceptProficienciesRefs<T extends Object>(
    Expression<T> Function($$ConceptProficienciesTableAnnotationComposer a) f,
  ) {
    final $$ConceptProficienciesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.conceptProficiencies,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ConceptProficienciesTableAnnotationComposer(
                $db: $db,
                $table: $db.conceptProficiencies,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> introducedConceptsRefs<T extends Object>(
    Expression<T> Function($$IntroducedConceptsTableAnnotationComposer a) f,
  ) {
    final $$IntroducedConceptsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.introducedConcepts,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$IntroducedConceptsTableAnnotationComposer(
                $db: $db,
                $table: $db.introducedConcepts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> citiesRefs<T extends Object>(
    Expression<T> Function($$CitiesTableAnnotationComposer a) f,
  ) {
    final $$CitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> conceptBandMilestonesRefs<T extends Object>(
    Expression<T> Function($$ConceptBandMilestonesTableAnnotationComposer a) f,
  ) {
    final $$ConceptBandMilestonesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.conceptBandMilestones,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ConceptBandMilestonesTableAnnotationComposer(
                $db: $db,
                $table: $db.conceptBandMilestones,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> storyBeatStatesRefs<T extends Object>(
    Expression<T> Function($$StoryBeatStatesTableAnnotationComposer a) f,
  ) {
    final $$StoryBeatStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storyBeatStates,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoryBeatStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.storyBeatStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayersTable,
          Player,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (Player, $$PlayersTableReferences),
          Player,
          PrefetchHooks Function({
            bool conceptProficienciesRefs,
            bool introducedConceptsRefs,
            bool citiesRefs,
            bool conceptBandMilestonesRefs,
            bool storyBeatStatesRefs,
          })
        > {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> gradeLevel = const Value.absent(),
                Value<int> lifetimeCoinsEarned = const Value.absent(),
                Value<int> creditBalance = const Value.absent(),
                Value<int> streakCount = const Value.absent(),
                Value<int> roundsPlayed = const Value.absent(),
                Value<int> guideStep = const Value.absent(),
                Value<int> guideHints = const Value.absent(),
                Value<String?> nextBuildingTypeId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> avatarConfig = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                name: name,
                gradeLevel: gradeLevel,
                lifetimeCoinsEarned: lifetimeCoinsEarned,
                creditBalance: creditBalance,
                streakCount: streakCount,
                roundsPlayed: roundsPlayed,
                guideStep: guideStep,
                guideHints: guideHints,
                nextBuildingTypeId: nextBuildingTypeId,
                createdAt: createdAt,
                avatarConfig: avatarConfig,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int gradeLevel,
                Value<int> lifetimeCoinsEarned = const Value.absent(),
                Value<int> creditBalance = const Value.absent(),
                Value<int> streakCount = const Value.absent(),
                Value<int> roundsPlayed = const Value.absent(),
                Value<int> guideStep = const Value.absent(),
                Value<int> guideHints = const Value.absent(),
                Value<String?> nextBuildingTypeId = const Value.absent(),
                required DateTime createdAt,
                Value<String?> avatarConfig = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                name: name,
                gradeLevel: gradeLevel,
                lifetimeCoinsEarned: lifetimeCoinsEarned,
                creditBalance: creditBalance,
                streakCount: streakCount,
                roundsPlayed: roundsPlayed,
                guideStep: guideStep,
                guideHints: guideHints,
                nextBuildingTypeId: nextBuildingTypeId,
                createdAt: createdAt,
                avatarConfig: avatarConfig,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                conceptProficienciesRefs = false,
                introducedConceptsRefs = false,
                citiesRefs = false,
                conceptBandMilestonesRefs = false,
                storyBeatStatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (conceptProficienciesRefs) db.conceptProficiencies,
                    if (introducedConceptsRefs) db.introducedConcepts,
                    if (citiesRefs) db.cities,
                    if (conceptBandMilestonesRefs) db.conceptBandMilestones,
                    if (storyBeatStatesRefs) db.storyBeatStates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (conceptProficienciesRefs)
                        await $_getPrefetchedData<
                          Player,
                          $PlayersTable,
                          ConceptProficiency
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._conceptProficienciesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).conceptProficienciesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.playerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (introducedConceptsRefs)
                        await $_getPrefetchedData<
                          Player,
                          $PlayersTable,
                          IntroducedConcept
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._introducedConceptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).introducedConceptsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.playerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (citiesRefs)
                        await $_getPrefetchedData<Player, $PlayersTable, City>(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._citiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).citiesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.playerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (conceptBandMilestonesRefs)
                        await $_getPrefetchedData<
                          Player,
                          $PlayersTable,
                          ConceptBandMilestone
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._conceptBandMilestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).conceptBandMilestonesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.playerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (storyBeatStatesRefs)
                        await $_getPrefetchedData<
                          Player,
                          $PlayersTable,
                          StoryBeatState
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._storyBeatStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).storyBeatStatesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.playerId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayersTable,
      Player,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (Player, $$PlayersTableReferences),
      Player,
      PrefetchHooks Function({
        bool conceptProficienciesRefs,
        bool introducedConceptsRefs,
        bool citiesRefs,
        bool conceptBandMilestonesRefs,
        bool storyBeatStatesRefs,
      })
    >;
typedef $$ConceptProficienciesTableCreateCompanionBuilder =
    ConceptProficienciesCompanion Function({
      required int playerId,
      required String conceptId,
      required double proficiency,
      Value<int> questionsAnswered,
      Value<int> questionsCorrect,
      Value<int> firstTryCorrectMc,
      Value<int> firstTryCorrectKeypad,
      required DateTime lastUpdatedAt,
      Value<int> rowid,
    });
typedef $$ConceptProficienciesTableUpdateCompanionBuilder =
    ConceptProficienciesCompanion Function({
      Value<int> playerId,
      Value<String> conceptId,
      Value<double> proficiency,
      Value<int> questionsAnswered,
      Value<int> questionsCorrect,
      Value<int> firstTryCorrectMc,
      Value<int> firstTryCorrectKeypad,
      Value<DateTime> lastUpdatedAt,
      Value<int> rowid,
    });

final class $$ConceptProficienciesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ConceptProficienciesTable,
          ConceptProficiency
        > {
  $$ConceptProficienciesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias(
        $_aliasNameGenerator(db.conceptProficiencies.playerId, db.players.id),
      );

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConceptProficienciesTableFilterComposer
    extends Composer<_$AppDatabase, $ConceptProficienciesTable> {
  $$ConceptProficienciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proficiency => $composableBuilder(
    column: $table.proficiency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionsAnswered => $composableBuilder(
    column: $table.questionsAnswered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionsCorrect => $composableBuilder(
    column: $table.questionsCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstTryCorrectMc => $composableBuilder(
    column: $table.firstTryCorrectMc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstTryCorrectKeypad => $composableBuilder(
    column: $table.firstTryCorrectKeypad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdatedAt => $composableBuilder(
    column: $table.lastUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptProficienciesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConceptProficienciesTable> {
  $$ConceptProficienciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proficiency => $composableBuilder(
    column: $table.proficiency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionsAnswered => $composableBuilder(
    column: $table.questionsAnswered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionsCorrect => $composableBuilder(
    column: $table.questionsCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstTryCorrectMc => $composableBuilder(
    column: $table.firstTryCorrectMc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstTryCorrectKeypad => $composableBuilder(
    column: $table.firstTryCorrectKeypad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdatedAt => $composableBuilder(
    column: $table.lastUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptProficienciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConceptProficienciesTable> {
  $$ConceptProficienciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<double> get proficiency => $composableBuilder(
    column: $table.proficiency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionsAnswered => $composableBuilder(
    column: $table.questionsAnswered,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionsCorrect => $composableBuilder(
    column: $table.questionsCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstTryCorrectMc => $composableBuilder(
    column: $table.firstTryCorrectMc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstTryCorrectKeypad => $composableBuilder(
    column: $table.firstTryCorrectKeypad,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUpdatedAt => $composableBuilder(
    column: $table.lastUpdatedAt,
    builder: (column) => column,
  );

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptProficienciesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConceptProficienciesTable,
          ConceptProficiency,
          $$ConceptProficienciesTableFilterComposer,
          $$ConceptProficienciesTableOrderingComposer,
          $$ConceptProficienciesTableAnnotationComposer,
          $$ConceptProficienciesTableCreateCompanionBuilder,
          $$ConceptProficienciesTableUpdateCompanionBuilder,
          (ConceptProficiency, $$ConceptProficienciesTableReferences),
          ConceptProficiency,
          PrefetchHooks Function({bool playerId})
        > {
  $$ConceptProficienciesTableTableManager(
    _$AppDatabase db,
    $ConceptProficienciesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConceptProficienciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConceptProficienciesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ConceptProficienciesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> playerId = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<double> proficiency = const Value.absent(),
                Value<int> questionsAnswered = const Value.absent(),
                Value<int> questionsCorrect = const Value.absent(),
                Value<int> firstTryCorrectMc = const Value.absent(),
                Value<int> firstTryCorrectKeypad = const Value.absent(),
                Value<DateTime> lastUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptProficienciesCompanion(
                playerId: playerId,
                conceptId: conceptId,
                proficiency: proficiency,
                questionsAnswered: questionsAnswered,
                questionsCorrect: questionsCorrect,
                firstTryCorrectMc: firstTryCorrectMc,
                firstTryCorrectKeypad: firstTryCorrectKeypad,
                lastUpdatedAt: lastUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int playerId,
                required String conceptId,
                required double proficiency,
                Value<int> questionsAnswered = const Value.absent(),
                Value<int> questionsCorrect = const Value.absent(),
                Value<int> firstTryCorrectMc = const Value.absent(),
                Value<int> firstTryCorrectKeypad = const Value.absent(),
                required DateTime lastUpdatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConceptProficienciesCompanion.insert(
                playerId: playerId,
                conceptId: conceptId,
                proficiency: proficiency,
                questionsAnswered: questionsAnswered,
                questionsCorrect: questionsCorrect,
                firstTryCorrectMc: firstTryCorrectMc,
                firstTryCorrectKeypad: firstTryCorrectKeypad,
                lastUpdatedAt: lastUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ConceptProficienciesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerId = false}) {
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
                    if (playerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playerId,
                                referencedTable:
                                    $$ConceptProficienciesTableReferences
                                        ._playerIdTable(db),
                                referencedColumn:
                                    $$ConceptProficienciesTableReferences
                                        ._playerIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ConceptProficienciesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConceptProficienciesTable,
      ConceptProficiency,
      $$ConceptProficienciesTableFilterComposer,
      $$ConceptProficienciesTableOrderingComposer,
      $$ConceptProficienciesTableAnnotationComposer,
      $$ConceptProficienciesTableCreateCompanionBuilder,
      $$ConceptProficienciesTableUpdateCompanionBuilder,
      (ConceptProficiency, $$ConceptProficienciesTableReferences),
      ConceptProficiency,
      PrefetchHooks Function({bool playerId})
    >;
typedef $$IntroducedConceptsTableCreateCompanionBuilder =
    IntroducedConceptsCompanion Function({
      required int playerId,
      required String conceptId,
      required DateTime introducedAt,
      Value<int> rowid,
    });
typedef $$IntroducedConceptsTableUpdateCompanionBuilder =
    IntroducedConceptsCompanion Function({
      Value<int> playerId,
      Value<String> conceptId,
      Value<DateTime> introducedAt,
      Value<int> rowid,
    });

final class $$IntroducedConceptsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $IntroducedConceptsTable,
          IntroducedConcept
        > {
  $$IntroducedConceptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias(
        $_aliasNameGenerator(db.introducedConcepts.playerId, db.players.id),
      );

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IntroducedConceptsTableFilterComposer
    extends Composer<_$AppDatabase, $IntroducedConceptsTable> {
  $$IntroducedConceptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get introducedAt => $composableBuilder(
    column: $table.introducedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntroducedConceptsTableOrderingComposer
    extends Composer<_$AppDatabase, $IntroducedConceptsTable> {
  $$IntroducedConceptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get introducedAt => $composableBuilder(
    column: $table.introducedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntroducedConceptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntroducedConceptsTable> {
  $$IntroducedConceptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<DateTime> get introducedAt => $composableBuilder(
    column: $table.introducedAt,
    builder: (column) => column,
  );

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntroducedConceptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntroducedConceptsTable,
          IntroducedConcept,
          $$IntroducedConceptsTableFilterComposer,
          $$IntroducedConceptsTableOrderingComposer,
          $$IntroducedConceptsTableAnnotationComposer,
          $$IntroducedConceptsTableCreateCompanionBuilder,
          $$IntroducedConceptsTableUpdateCompanionBuilder,
          (IntroducedConcept, $$IntroducedConceptsTableReferences),
          IntroducedConcept,
          PrefetchHooks Function({bool playerId})
        > {
  $$IntroducedConceptsTableTableManager(
    _$AppDatabase db,
    $IntroducedConceptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntroducedConceptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntroducedConceptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntroducedConceptsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> playerId = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<DateTime> introducedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IntroducedConceptsCompanion(
                playerId: playerId,
                conceptId: conceptId,
                introducedAt: introducedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int playerId,
                required String conceptId,
                required DateTime introducedAt,
                Value<int> rowid = const Value.absent(),
              }) => IntroducedConceptsCompanion.insert(
                playerId: playerId,
                conceptId: conceptId,
                introducedAt: introducedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$IntroducedConceptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerId = false}) {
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
                    if (playerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playerId,
                                referencedTable:
                                    $$IntroducedConceptsTableReferences
                                        ._playerIdTable(db),
                                referencedColumn:
                                    $$IntroducedConceptsTableReferences
                                        ._playerIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$IntroducedConceptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntroducedConceptsTable,
      IntroducedConcept,
      $$IntroducedConceptsTableFilterComposer,
      $$IntroducedConceptsTableOrderingComposer,
      $$IntroducedConceptsTableAnnotationComposer,
      $$IntroducedConceptsTableCreateCompanionBuilder,
      $$IntroducedConceptsTableUpdateCompanionBuilder,
      (IntroducedConcept, $$IntroducedConceptsTableReferences),
      IntroducedConcept,
      PrefetchHooks Function({bool playerId})
    >;
typedef $$ConceptsTableCreateCompanionBuilder =
    ConceptsCompanion Function({
      required String id,
      required String name,
      required String shortLabel,
      required String categoryId,
      required int primaryGrade,
      Value<String> prereqIdsCsv,
      required String sourceStrategy,
      required String diagramRequirement,
      required int categoryRowOrder,
      Value<int> rowid,
    });
typedef $$ConceptsTableUpdateCompanionBuilder =
    ConceptsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> shortLabel,
      Value<String> categoryId,
      Value<int> primaryGrade,
      Value<String> prereqIdsCsv,
      Value<String> sourceStrategy,
      Value<String> diagramRequirement,
      Value<int> categoryRowOrder,
      Value<int> rowid,
    });

class $$ConceptsTableFilterComposer
    extends Composer<_$AppDatabase, $ConceptsTable> {
  $$ConceptsTableFilterComposer({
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

  ColumnFilters<String> get shortLabel => $composableBuilder(
    column: $table.shortLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get primaryGrade => $composableBuilder(
    column: $table.primaryGrade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prereqIdsCsv => $composableBuilder(
    column: $table.prereqIdsCsv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceStrategy => $composableBuilder(
    column: $table.sourceStrategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagramRequirement => $composableBuilder(
    column: $table.diagramRequirement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryRowOrder => $composableBuilder(
    column: $table.categoryRowOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConceptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConceptsTable> {
  $$ConceptsTableOrderingComposer({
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

  ColumnOrderings<String> get shortLabel => $composableBuilder(
    column: $table.shortLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get primaryGrade => $composableBuilder(
    column: $table.primaryGrade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prereqIdsCsv => $composableBuilder(
    column: $table.prereqIdsCsv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceStrategy => $composableBuilder(
    column: $table.sourceStrategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagramRequirement => $composableBuilder(
    column: $table.diagramRequirement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryRowOrder => $composableBuilder(
    column: $table.categoryRowOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConceptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConceptsTable> {
  $$ConceptsTableAnnotationComposer({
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

  GeneratedColumn<String> get shortLabel => $composableBuilder(
    column: $table.shortLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get primaryGrade => $composableBuilder(
    column: $table.primaryGrade,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prereqIdsCsv => $composableBuilder(
    column: $table.prereqIdsCsv,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceStrategy => $composableBuilder(
    column: $table.sourceStrategy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diagramRequirement => $composableBuilder(
    column: $table.diagramRequirement,
    builder: (column) => column,
  );

  GeneratedColumn<int> get categoryRowOrder => $composableBuilder(
    column: $table.categoryRowOrder,
    builder: (column) => column,
  );
}

class $$ConceptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConceptsTable,
          CatalogConcept,
          $$ConceptsTableFilterComposer,
          $$ConceptsTableOrderingComposer,
          $$ConceptsTableAnnotationComposer,
          $$ConceptsTableCreateCompanionBuilder,
          $$ConceptsTableUpdateCompanionBuilder,
          (
            CatalogConcept,
            BaseReferences<_$AppDatabase, $ConceptsTable, CatalogConcept>,
          ),
          CatalogConcept,
          PrefetchHooks Function()
        > {
  $$ConceptsTableTableManager(_$AppDatabase db, $ConceptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConceptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConceptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConceptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> shortLabel = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> primaryGrade = const Value.absent(),
                Value<String> prereqIdsCsv = const Value.absent(),
                Value<String> sourceStrategy = const Value.absent(),
                Value<String> diagramRequirement = const Value.absent(),
                Value<int> categoryRowOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptsCompanion(
                id: id,
                name: name,
                shortLabel: shortLabel,
                categoryId: categoryId,
                primaryGrade: primaryGrade,
                prereqIdsCsv: prereqIdsCsv,
                sourceStrategy: sourceStrategy,
                diagramRequirement: diagramRequirement,
                categoryRowOrder: categoryRowOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String shortLabel,
                required String categoryId,
                required int primaryGrade,
                Value<String> prereqIdsCsv = const Value.absent(),
                required String sourceStrategy,
                required String diagramRequirement,
                required int categoryRowOrder,
                Value<int> rowid = const Value.absent(),
              }) => ConceptsCompanion.insert(
                id: id,
                name: name,
                shortLabel: shortLabel,
                categoryId: categoryId,
                primaryGrade: primaryGrade,
                prereqIdsCsv: prereqIdsCsv,
                sourceStrategy: sourceStrategy,
                diagramRequirement: diagramRequirement,
                categoryRowOrder: categoryRowOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConceptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConceptsTable,
      CatalogConcept,
      $$ConceptsTableFilterComposer,
      $$ConceptsTableOrderingComposer,
      $$ConceptsTableAnnotationComposer,
      $$ConceptsTableCreateCompanionBuilder,
      $$ConceptsTableUpdateCompanionBuilder,
      (
        CatalogConcept,
        BaseReferences<_$AppDatabase, $ConceptsTable, CatalogConcept>,
      ),
      CatalogConcept,
      PrefetchHooks Function()
    >;
typedef $$DatasetQuestionsTableCreateCompanionBuilder =
    DatasetQuestionsCompanion Function({
      required String id,
      required String conceptId,
      required String prompt,
      required String correctAnswer,
      required String distractorsJson,
      required String explanationJson,
      required String source,
      required String sourceModule,
      required String license,
      Value<String> answerFormat,
      Value<int> rowid,
    });
typedef $$DatasetQuestionsTableUpdateCompanionBuilder =
    DatasetQuestionsCompanion Function({
      Value<String> id,
      Value<String> conceptId,
      Value<String> prompt,
      Value<String> correctAnswer,
      Value<String> distractorsJson,
      Value<String> explanationJson,
      Value<String> source,
      Value<String> sourceModule,
      Value<String> license,
      Value<String> answerFormat,
      Value<int> rowid,
    });

class $$DatasetQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $DatasetQuestionsTable> {
  $$DatasetQuestionsTableFilterComposer({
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

  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get distractorsJson => $composableBuilder(
    column: $table.distractorsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceModule => $composableBuilder(
    column: $table.sourceModule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerFormat => $composableBuilder(
    column: $table.answerFormat,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DatasetQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DatasetQuestionsTable> {
  $$DatasetQuestionsTableOrderingComposer({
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

  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distractorsJson => $composableBuilder(
    column: $table.distractorsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceModule => $composableBuilder(
    column: $table.sourceModule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerFormat => $composableBuilder(
    column: $table.answerFormat,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DatasetQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DatasetQuestionsTable> {
  $$DatasetQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get distractorsJson => $composableBuilder(
    column: $table.distractorsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceModule => $composableBuilder(
    column: $table.sourceModule,
    builder: (column) => column,
  );

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<String> get answerFormat => $composableBuilder(
    column: $table.answerFormat,
    builder: (column) => column,
  );
}

class $$DatasetQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DatasetQuestionsTable,
          DatasetQuestionRow,
          $$DatasetQuestionsTableFilterComposer,
          $$DatasetQuestionsTableOrderingComposer,
          $$DatasetQuestionsTableAnnotationComposer,
          $$DatasetQuestionsTableCreateCompanionBuilder,
          $$DatasetQuestionsTableUpdateCompanionBuilder,
          (
            DatasetQuestionRow,
            BaseReferences<
              _$AppDatabase,
              $DatasetQuestionsTable,
              DatasetQuestionRow
            >,
          ),
          DatasetQuestionRow,
          PrefetchHooks Function()
        > {
  $$DatasetQuestionsTableTableManager(
    _$AppDatabase db,
    $DatasetQuestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DatasetQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DatasetQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DatasetQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<String> correctAnswer = const Value.absent(),
                Value<String> distractorsJson = const Value.absent(),
                Value<String> explanationJson = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> sourceModule = const Value.absent(),
                Value<String> license = const Value.absent(),
                Value<String> answerFormat = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DatasetQuestionsCompanion(
                id: id,
                conceptId: conceptId,
                prompt: prompt,
                correctAnswer: correctAnswer,
                distractorsJson: distractorsJson,
                explanationJson: explanationJson,
                source: source,
                sourceModule: sourceModule,
                license: license,
                answerFormat: answerFormat,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conceptId,
                required String prompt,
                required String correctAnswer,
                required String distractorsJson,
                required String explanationJson,
                required String source,
                required String sourceModule,
                required String license,
                Value<String> answerFormat = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DatasetQuestionsCompanion.insert(
                id: id,
                conceptId: conceptId,
                prompt: prompt,
                correctAnswer: correctAnswer,
                distractorsJson: distractorsJson,
                explanationJson: explanationJson,
                source: source,
                sourceModule: sourceModule,
                license: license,
                answerFormat: answerFormat,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DatasetQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DatasetQuestionsTable,
      DatasetQuestionRow,
      $$DatasetQuestionsTableFilterComposer,
      $$DatasetQuestionsTableOrderingComposer,
      $$DatasetQuestionsTableAnnotationComposer,
      $$DatasetQuestionsTableCreateCompanionBuilder,
      $$DatasetQuestionsTableUpdateCompanionBuilder,
      (
        DatasetQuestionRow,
        BaseReferences<
          _$AppDatabase,
          $DatasetQuestionsTable,
          DatasetQuestionRow
        >,
      ),
      DatasetQuestionRow,
      PrefetchHooks Function()
    >;
typedef $$CitiesTableCreateCompanionBuilder =
    CitiesCompanion Function({
      Value<int> id,
      required int playerId,
      required String cityMapId,
      Value<int> population,
      required DateTime createdAt,
    });
typedef $$CitiesTableUpdateCompanionBuilder =
    CitiesCompanion Function({
      Value<int> id,
      Value<int> playerId,
      Value<String> cityMapId,
      Value<int> population,
      Value<DateTime> createdAt,
    });

final class $$CitiesTableReferences
    extends BaseReferences<_$AppDatabase, $CitiesTable, City> {
  $$CitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlayersTable _playerIdTable(_$AppDatabase db) => db.players
      .createAlias($_aliasNameGenerator(db.cities.playerId, db.players.id));

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OwnedLandBlocksTable, List<OwnedLandBlock>>
  _ownedLandBlocksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ownedLandBlocks,
    aliasName: $_aliasNameGenerator(db.cities.id, db.ownedLandBlocks.cityId),
  );

  $$OwnedLandBlocksTableProcessedTableManager get ownedLandBlocksRefs {
    final manager = $$OwnedLandBlocksTableTableManager(
      $_db,
      $_db.ownedLandBlocks,
    ).filter((f) => f.cityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _ownedLandBlocksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BuildingPlacementsTable, List<BuildingPlacement>>
  _buildingPlacementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.buildingPlacements,
        aliasName: $_aliasNameGenerator(
          db.cities.id,
          db.buildingPlacements.cityId,
        ),
      );

  $$BuildingPlacementsTableProcessedTableManager get buildingPlacementsRefs {
    final manager = $$BuildingPlacementsTableTableManager(
      $_db,
      $_db.buildingPlacements,
    ).filter((f) => f.cityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _buildingPlacementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConstructionSitesTable, List<ConstructionSiteRow>>
  _constructionSitesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.constructionSites,
        aliasName: $_aliasNameGenerator(
          db.cities.id,
          db.constructionSites.cityId,
        ),
      );

  $$ConstructionSitesTableProcessedTableManager get constructionSitesRefs {
    final manager = $$ConstructionSitesTableTableManager(
      $_db,
      $_db.constructionSites,
    ).filter((f) => f.cityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _constructionSitesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DemolishedBuildingsTable,
    List<DemolishedBuildingRow>
  >
  _demolishedBuildingsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.demolishedBuildings,
        aliasName: $_aliasNameGenerator(
          db.cities.id,
          db.demolishedBuildings.cityId,
        ),
      );

  $$DemolishedBuildingsTableProcessedTableManager get demolishedBuildingsRefs {
    final manager = $$DemolishedBuildingsTableTableManager(
      $_db,
      $_db.demolishedBuildings,
    ).filter((f) => f.cityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _demolishedBuildingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CitiesTableFilterComposer
    extends Composer<_$AppDatabase, $CitiesTable> {
  $$CitiesTableFilterComposer({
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

  ColumnFilters<String> get cityMapId => $composableBuilder(
    column: $table.cityMapId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get population => $composableBuilder(
    column: $table.population,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ownedLandBlocksRefs(
    Expression<bool> Function($$OwnedLandBlocksTableFilterComposer f) f,
  ) {
    final $$OwnedLandBlocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownedLandBlocks,
      getReferencedColumn: (t) => t.cityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnedLandBlocksTableFilterComposer(
            $db: $db,
            $table: $db.ownedLandBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> buildingPlacementsRefs(
    Expression<bool> Function($$BuildingPlacementsTableFilterComposer f) f,
  ) {
    final $$BuildingPlacementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.buildingPlacements,
      getReferencedColumn: (t) => t.cityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildingPlacementsTableFilterComposer(
            $db: $db,
            $table: $db.buildingPlacements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> constructionSitesRefs(
    Expression<bool> Function($$ConstructionSitesTableFilterComposer f) f,
  ) {
    final $$ConstructionSitesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.constructionSites,
      getReferencedColumn: (t) => t.cityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConstructionSitesTableFilterComposer(
            $db: $db,
            $table: $db.constructionSites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> demolishedBuildingsRefs(
    Expression<bool> Function($$DemolishedBuildingsTableFilterComposer f) f,
  ) {
    final $$DemolishedBuildingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.demolishedBuildings,
      getReferencedColumn: (t) => t.cityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DemolishedBuildingsTableFilterComposer(
            $db: $db,
            $table: $db.demolishedBuildings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $CitiesTable> {
  $$CitiesTableOrderingComposer({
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

  ColumnOrderings<String> get cityMapId => $composableBuilder(
    column: $table.cityMapId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get population => $composableBuilder(
    column: $table.population,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CitiesTable> {
  $$CitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cityMapId =>
      $composableBuilder(column: $table.cityMapId, builder: (column) => column);

  GeneratedColumn<int> get population => $composableBuilder(
    column: $table.population,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ownedLandBlocksRefs<T extends Object>(
    Expression<T> Function($$OwnedLandBlocksTableAnnotationComposer a) f,
  ) {
    final $$OwnedLandBlocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownedLandBlocks,
      getReferencedColumn: (t) => t.cityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnedLandBlocksTableAnnotationComposer(
            $db: $db,
            $table: $db.ownedLandBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> buildingPlacementsRefs<T extends Object>(
    Expression<T> Function($$BuildingPlacementsTableAnnotationComposer a) f,
  ) {
    final $$BuildingPlacementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.buildingPlacements,
          getReferencedColumn: (t) => t.cityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BuildingPlacementsTableAnnotationComposer(
                $db: $db,
                $table: $db.buildingPlacements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> constructionSitesRefs<T extends Object>(
    Expression<T> Function($$ConstructionSitesTableAnnotationComposer a) f,
  ) {
    final $$ConstructionSitesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.constructionSites,
          getReferencedColumn: (t) => t.cityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ConstructionSitesTableAnnotationComposer(
                $db: $db,
                $table: $db.constructionSites,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> demolishedBuildingsRefs<T extends Object>(
    Expression<T> Function($$DemolishedBuildingsTableAnnotationComposer a) f,
  ) {
    final $$DemolishedBuildingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.demolishedBuildings,
          getReferencedColumn: (t) => t.cityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DemolishedBuildingsTableAnnotationComposer(
                $db: $db,
                $table: $db.demolishedBuildings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CitiesTable,
          City,
          $$CitiesTableFilterComposer,
          $$CitiesTableOrderingComposer,
          $$CitiesTableAnnotationComposer,
          $$CitiesTableCreateCompanionBuilder,
          $$CitiesTableUpdateCompanionBuilder,
          (City, $$CitiesTableReferences),
          City,
          PrefetchHooks Function({
            bool playerId,
            bool ownedLandBlocksRefs,
            bool buildingPlacementsRefs,
            bool constructionSitesRefs,
            bool demolishedBuildingsRefs,
          })
        > {
  $$CitiesTableTableManager(_$AppDatabase db, $CitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playerId = const Value.absent(),
                Value<String> cityMapId = const Value.absent(),
                Value<int> population = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CitiesCompanion(
                id: id,
                playerId: playerId,
                cityMapId: cityMapId,
                population: population,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playerId,
                required String cityMapId,
                Value<int> population = const Value.absent(),
                required DateTime createdAt,
              }) => CitiesCompanion.insert(
                id: id,
                playerId: playerId,
                cityMapId: cityMapId,
                population: population,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$CitiesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                playerId = false,
                ownedLandBlocksRefs = false,
                buildingPlacementsRefs = false,
                constructionSitesRefs = false,
                demolishedBuildingsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ownedLandBlocksRefs) db.ownedLandBlocks,
                    if (buildingPlacementsRefs) db.buildingPlacements,
                    if (constructionSitesRefs) db.constructionSites,
                    if (demolishedBuildingsRefs) db.demolishedBuildings,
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
                        if (playerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.playerId,
                                    referencedTable: $$CitiesTableReferences
                                        ._playerIdTable(db),
                                    referencedColumn: $$CitiesTableReferences
                                        ._playerIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ownedLandBlocksRefs)
                        await $_getPrefetchedData<
                          City,
                          $CitiesTable,
                          OwnedLandBlock
                        >(
                          currentTable: table,
                          referencedTable: $$CitiesTableReferences
                              ._ownedLandBlocksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).ownedLandBlocksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.cityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (buildingPlacementsRefs)
                        await $_getPrefetchedData<
                          City,
                          $CitiesTable,
                          BuildingPlacement
                        >(
                          currentTable: table,
                          referencedTable: $$CitiesTableReferences
                              ._buildingPlacementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).buildingPlacementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.cityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (constructionSitesRefs)
                        await $_getPrefetchedData<
                          City,
                          $CitiesTable,
                          ConstructionSiteRow
                        >(
                          currentTable: table,
                          referencedTable: $$CitiesTableReferences
                              ._constructionSitesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).constructionSitesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.cityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (demolishedBuildingsRefs)
                        await $_getPrefetchedData<
                          City,
                          $CitiesTable,
                          DemolishedBuildingRow
                        >(
                          currentTable: table,
                          referencedTable: $$CitiesTableReferences
                              ._demolishedBuildingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).demolishedBuildingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.cityId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CitiesTable,
      City,
      $$CitiesTableFilterComposer,
      $$CitiesTableOrderingComposer,
      $$CitiesTableAnnotationComposer,
      $$CitiesTableCreateCompanionBuilder,
      $$CitiesTableUpdateCompanionBuilder,
      (City, $$CitiesTableReferences),
      City,
      PrefetchHooks Function({
        bool playerId,
        bool ownedLandBlocksRefs,
        bool buildingPlacementsRefs,
        bool constructionSitesRefs,
        bool demolishedBuildingsRefs,
      })
    >;
typedef $$OwnedLandBlocksTableCreateCompanionBuilder =
    OwnedLandBlocksCompanion Function({
      required int cityId,
      required int blockX,
      required int blockY,
      Value<int> rowid,
    });
typedef $$OwnedLandBlocksTableUpdateCompanionBuilder =
    OwnedLandBlocksCompanion Function({
      Value<int> cityId,
      Value<int> blockX,
      Value<int> blockY,
      Value<int> rowid,
    });

final class $$OwnedLandBlocksTableReferences
    extends
        BaseReferences<_$AppDatabase, $OwnedLandBlocksTable, OwnedLandBlock> {
  $$OwnedLandBlocksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CitiesTable _cityIdTable(_$AppDatabase db) => db.cities.createAlias(
    $_aliasNameGenerator(db.ownedLandBlocks.cityId, db.cities.id),
  );

  $$CitiesTableProcessedTableManager get cityId {
    final $_column = $_itemColumn<int>('city_id')!;

    final manager = $$CitiesTableTableManager(
      $_db,
      $_db.cities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OwnedLandBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $OwnedLandBlocksTable> {
  $$OwnedLandBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get blockX => $composableBuilder(
    column: $table.blockX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blockY => $composableBuilder(
    column: $table.blockY,
    builder: (column) => ColumnFilters(column),
  );

  $$CitiesTableFilterComposer get cityId {
    final $$CitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableFilterComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OwnedLandBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnedLandBlocksTable> {
  $$OwnedLandBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get blockX => $composableBuilder(
    column: $table.blockX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blockY => $composableBuilder(
    column: $table.blockY,
    builder: (column) => ColumnOrderings(column),
  );

  $$CitiesTableOrderingComposer get cityId {
    final $$CitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableOrderingComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OwnedLandBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnedLandBlocksTable> {
  $$OwnedLandBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get blockX =>
      $composableBuilder(column: $table.blockX, builder: (column) => column);

  GeneratedColumn<int> get blockY =>
      $composableBuilder(column: $table.blockY, builder: (column) => column);

  $$CitiesTableAnnotationComposer get cityId {
    final $$CitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OwnedLandBlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnedLandBlocksTable,
          OwnedLandBlock,
          $$OwnedLandBlocksTableFilterComposer,
          $$OwnedLandBlocksTableOrderingComposer,
          $$OwnedLandBlocksTableAnnotationComposer,
          $$OwnedLandBlocksTableCreateCompanionBuilder,
          $$OwnedLandBlocksTableUpdateCompanionBuilder,
          (OwnedLandBlock, $$OwnedLandBlocksTableReferences),
          OwnedLandBlock,
          PrefetchHooks Function({bool cityId})
        > {
  $$OwnedLandBlocksTableTableManager(
    _$AppDatabase db,
    $OwnedLandBlocksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnedLandBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnedLandBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnedLandBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> cityId = const Value.absent(),
                Value<int> blockX = const Value.absent(),
                Value<int> blockY = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnedLandBlocksCompanion(
                cityId: cityId,
                blockX: blockX,
                blockY: blockY,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int cityId,
                required int blockX,
                required int blockY,
                Value<int> rowid = const Value.absent(),
              }) => OwnedLandBlocksCompanion.insert(
                cityId: cityId,
                blockX: blockX,
                blockY: blockY,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OwnedLandBlocksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cityId = false}) {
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
                    if (cityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cityId,
                                referencedTable:
                                    $$OwnedLandBlocksTableReferences
                                        ._cityIdTable(db),
                                referencedColumn:
                                    $$OwnedLandBlocksTableReferences
                                        ._cityIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$OwnedLandBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnedLandBlocksTable,
      OwnedLandBlock,
      $$OwnedLandBlocksTableFilterComposer,
      $$OwnedLandBlocksTableOrderingComposer,
      $$OwnedLandBlocksTableAnnotationComposer,
      $$OwnedLandBlocksTableCreateCompanionBuilder,
      $$OwnedLandBlocksTableUpdateCompanionBuilder,
      (OwnedLandBlock, $$OwnedLandBlocksTableReferences),
      OwnedLandBlock,
      PrefetchHooks Function({bool cityId})
    >;
typedef $$BuildingPlacementsTableCreateCompanionBuilder =
    BuildingPlacementsCompanion Function({
      Value<int> id,
      required int cityId,
      required String buildingTypeId,
      required int gridX,
      required int gridY,
      required int placedAtRound,
    });
typedef $$BuildingPlacementsTableUpdateCompanionBuilder =
    BuildingPlacementsCompanion Function({
      Value<int> id,
      Value<int> cityId,
      Value<String> buildingTypeId,
      Value<int> gridX,
      Value<int> gridY,
      Value<int> placedAtRound,
    });

final class $$BuildingPlacementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BuildingPlacementsTable,
          BuildingPlacement
        > {
  $$BuildingPlacementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CitiesTable _cityIdTable(_$AppDatabase db) => db.cities.createAlias(
    $_aliasNameGenerator(db.buildingPlacements.cityId, db.cities.id),
  );

  $$CitiesTableProcessedTableManager get cityId {
    final $_column = $_itemColumn<int>('city_id')!;

    final manager = $$CitiesTableTableManager(
      $_db,
      $_db.cities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BuildingPlacementsTableFilterComposer
    extends Composer<_$AppDatabase, $BuildingPlacementsTable> {
  $$BuildingPlacementsTableFilterComposer({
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

  ColumnFilters<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridX => $composableBuilder(
    column: $table.gridX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridY => $composableBuilder(
    column: $table.gridY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get placedAtRound => $composableBuilder(
    column: $table.placedAtRound,
    builder: (column) => ColumnFilters(column),
  );

  $$CitiesTableFilterComposer get cityId {
    final $$CitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableFilterComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BuildingPlacementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BuildingPlacementsTable> {
  $$BuildingPlacementsTableOrderingComposer({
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

  ColumnOrderings<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridX => $composableBuilder(
    column: $table.gridX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridY => $composableBuilder(
    column: $table.gridY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get placedAtRound => $composableBuilder(
    column: $table.placedAtRound,
    builder: (column) => ColumnOrderings(column),
  );

  $$CitiesTableOrderingComposer get cityId {
    final $$CitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableOrderingComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BuildingPlacementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BuildingPlacementsTable> {
  $$BuildingPlacementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gridX =>
      $composableBuilder(column: $table.gridX, builder: (column) => column);

  GeneratedColumn<int> get gridY =>
      $composableBuilder(column: $table.gridY, builder: (column) => column);

  GeneratedColumn<int> get placedAtRound => $composableBuilder(
    column: $table.placedAtRound,
    builder: (column) => column,
  );

  $$CitiesTableAnnotationComposer get cityId {
    final $$CitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BuildingPlacementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BuildingPlacementsTable,
          BuildingPlacement,
          $$BuildingPlacementsTableFilterComposer,
          $$BuildingPlacementsTableOrderingComposer,
          $$BuildingPlacementsTableAnnotationComposer,
          $$BuildingPlacementsTableCreateCompanionBuilder,
          $$BuildingPlacementsTableUpdateCompanionBuilder,
          (BuildingPlacement, $$BuildingPlacementsTableReferences),
          BuildingPlacement,
          PrefetchHooks Function({bool cityId})
        > {
  $$BuildingPlacementsTableTableManager(
    _$AppDatabase db,
    $BuildingPlacementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BuildingPlacementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BuildingPlacementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BuildingPlacementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cityId = const Value.absent(),
                Value<String> buildingTypeId = const Value.absent(),
                Value<int> gridX = const Value.absent(),
                Value<int> gridY = const Value.absent(),
                Value<int> placedAtRound = const Value.absent(),
              }) => BuildingPlacementsCompanion(
                id: id,
                cityId: cityId,
                buildingTypeId: buildingTypeId,
                gridX: gridX,
                gridY: gridY,
                placedAtRound: placedAtRound,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cityId,
                required String buildingTypeId,
                required int gridX,
                required int gridY,
                required int placedAtRound,
              }) => BuildingPlacementsCompanion.insert(
                id: id,
                cityId: cityId,
                buildingTypeId: buildingTypeId,
                gridX: gridX,
                gridY: gridY,
                placedAtRound: placedAtRound,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BuildingPlacementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cityId = false}) {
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
                    if (cityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cityId,
                                referencedTable:
                                    $$BuildingPlacementsTableReferences
                                        ._cityIdTable(db),
                                referencedColumn:
                                    $$BuildingPlacementsTableReferences
                                        ._cityIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$BuildingPlacementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BuildingPlacementsTable,
      BuildingPlacement,
      $$BuildingPlacementsTableFilterComposer,
      $$BuildingPlacementsTableOrderingComposer,
      $$BuildingPlacementsTableAnnotationComposer,
      $$BuildingPlacementsTableCreateCompanionBuilder,
      $$BuildingPlacementsTableUpdateCompanionBuilder,
      (BuildingPlacement, $$BuildingPlacementsTableReferences),
      BuildingPlacement,
      PrefetchHooks Function({bool cityId})
    >;
typedef $$ConstructionSitesTableCreateCompanionBuilder =
    ConstructionSitesCompanion Function({
      Value<int> id,
      required int cityId,
      required String goalKind,
      Value<String?> buildingTypeId,
      Value<int?> gridX,
      Value<int?> gridY,
      Value<int?> upgradesFromPlacementId,
      Value<String?> eventId,
      Value<int?> venuePlacementId,
      Value<int?> blockX,
      Value<int?> blockY,
      Value<String?> landBlocks,
      Value<int> paidCoins,
      required int startedAtRound,
    });
typedef $$ConstructionSitesTableUpdateCompanionBuilder =
    ConstructionSitesCompanion Function({
      Value<int> id,
      Value<int> cityId,
      Value<String> goalKind,
      Value<String?> buildingTypeId,
      Value<int?> gridX,
      Value<int?> gridY,
      Value<int?> upgradesFromPlacementId,
      Value<String?> eventId,
      Value<int?> venuePlacementId,
      Value<int?> blockX,
      Value<int?> blockY,
      Value<String?> landBlocks,
      Value<int> paidCoins,
      Value<int> startedAtRound,
    });

final class $$ConstructionSitesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ConstructionSitesTable,
          ConstructionSiteRow
        > {
  $$ConstructionSitesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CitiesTable _cityIdTable(_$AppDatabase db) => db.cities.createAlias(
    $_aliasNameGenerator(db.constructionSites.cityId, db.cities.id),
  );

  $$CitiesTableProcessedTableManager get cityId {
    final $_column = $_itemColumn<int>('city_id')!;

    final manager = $$CitiesTableTableManager(
      $_db,
      $_db.cities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConstructionSitesTableFilterComposer
    extends Composer<_$AppDatabase, $ConstructionSitesTable> {
  $$ConstructionSitesTableFilterComposer({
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

  ColumnFilters<String> get goalKind => $composableBuilder(
    column: $table.goalKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridX => $composableBuilder(
    column: $table.gridX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridY => $composableBuilder(
    column: $table.gridY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get upgradesFromPlacementId => $composableBuilder(
    column: $table.upgradesFromPlacementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get venuePlacementId => $composableBuilder(
    column: $table.venuePlacementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blockX => $composableBuilder(
    column: $table.blockX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blockY => $composableBuilder(
    column: $table.blockY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get landBlocks => $composableBuilder(
    column: $table.landBlocks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidCoins => $composableBuilder(
    column: $table.paidCoins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtRound => $composableBuilder(
    column: $table.startedAtRound,
    builder: (column) => ColumnFilters(column),
  );

  $$CitiesTableFilterComposer get cityId {
    final $$CitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableFilterComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConstructionSitesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConstructionSitesTable> {
  $$ConstructionSitesTableOrderingComposer({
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

  ColumnOrderings<String> get goalKind => $composableBuilder(
    column: $table.goalKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridX => $composableBuilder(
    column: $table.gridX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridY => $composableBuilder(
    column: $table.gridY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get upgradesFromPlacementId => $composableBuilder(
    column: $table.upgradesFromPlacementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get venuePlacementId => $composableBuilder(
    column: $table.venuePlacementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blockX => $composableBuilder(
    column: $table.blockX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blockY => $composableBuilder(
    column: $table.blockY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get landBlocks => $composableBuilder(
    column: $table.landBlocks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidCoins => $composableBuilder(
    column: $table.paidCoins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtRound => $composableBuilder(
    column: $table.startedAtRound,
    builder: (column) => ColumnOrderings(column),
  );

  $$CitiesTableOrderingComposer get cityId {
    final $$CitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableOrderingComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConstructionSitesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConstructionSitesTable> {
  $$ConstructionSitesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get goalKind =>
      $composableBuilder(column: $table.goalKind, builder: (column) => column);

  GeneratedColumn<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gridX =>
      $composableBuilder(column: $table.gridX, builder: (column) => column);

  GeneratedColumn<int> get gridY =>
      $composableBuilder(column: $table.gridY, builder: (column) => column);

  GeneratedColumn<int> get upgradesFromPlacementId => $composableBuilder(
    column: $table.upgradesFromPlacementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<int> get venuePlacementId => $composableBuilder(
    column: $table.venuePlacementId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get blockX =>
      $composableBuilder(column: $table.blockX, builder: (column) => column);

  GeneratedColumn<int> get blockY =>
      $composableBuilder(column: $table.blockY, builder: (column) => column);

  GeneratedColumn<String> get landBlocks => $composableBuilder(
    column: $table.landBlocks,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidCoins =>
      $composableBuilder(column: $table.paidCoins, builder: (column) => column);

  GeneratedColumn<int> get startedAtRound => $composableBuilder(
    column: $table.startedAtRound,
    builder: (column) => column,
  );

  $$CitiesTableAnnotationComposer get cityId {
    final $$CitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConstructionSitesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConstructionSitesTable,
          ConstructionSiteRow,
          $$ConstructionSitesTableFilterComposer,
          $$ConstructionSitesTableOrderingComposer,
          $$ConstructionSitesTableAnnotationComposer,
          $$ConstructionSitesTableCreateCompanionBuilder,
          $$ConstructionSitesTableUpdateCompanionBuilder,
          (ConstructionSiteRow, $$ConstructionSitesTableReferences),
          ConstructionSiteRow,
          PrefetchHooks Function({bool cityId})
        > {
  $$ConstructionSitesTableTableManager(
    _$AppDatabase db,
    $ConstructionSitesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConstructionSitesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConstructionSitesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConstructionSitesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cityId = const Value.absent(),
                Value<String> goalKind = const Value.absent(),
                Value<String?> buildingTypeId = const Value.absent(),
                Value<int?> gridX = const Value.absent(),
                Value<int?> gridY = const Value.absent(),
                Value<int?> upgradesFromPlacementId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<int?> venuePlacementId = const Value.absent(),
                Value<int?> blockX = const Value.absent(),
                Value<int?> blockY = const Value.absent(),
                Value<String?> landBlocks = const Value.absent(),
                Value<int> paidCoins = const Value.absent(),
                Value<int> startedAtRound = const Value.absent(),
              }) => ConstructionSitesCompanion(
                id: id,
                cityId: cityId,
                goalKind: goalKind,
                buildingTypeId: buildingTypeId,
                gridX: gridX,
                gridY: gridY,
                upgradesFromPlacementId: upgradesFromPlacementId,
                eventId: eventId,
                venuePlacementId: venuePlacementId,
                blockX: blockX,
                blockY: blockY,
                landBlocks: landBlocks,
                paidCoins: paidCoins,
                startedAtRound: startedAtRound,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cityId,
                required String goalKind,
                Value<String?> buildingTypeId = const Value.absent(),
                Value<int?> gridX = const Value.absent(),
                Value<int?> gridY = const Value.absent(),
                Value<int?> upgradesFromPlacementId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<int?> venuePlacementId = const Value.absent(),
                Value<int?> blockX = const Value.absent(),
                Value<int?> blockY = const Value.absent(),
                Value<String?> landBlocks = const Value.absent(),
                Value<int> paidCoins = const Value.absent(),
                required int startedAtRound,
              }) => ConstructionSitesCompanion.insert(
                id: id,
                cityId: cityId,
                goalKind: goalKind,
                buildingTypeId: buildingTypeId,
                gridX: gridX,
                gridY: gridY,
                upgradesFromPlacementId: upgradesFromPlacementId,
                eventId: eventId,
                venuePlacementId: venuePlacementId,
                blockX: blockX,
                blockY: blockY,
                landBlocks: landBlocks,
                paidCoins: paidCoins,
                startedAtRound: startedAtRound,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ConstructionSitesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cityId = false}) {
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
                    if (cityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cityId,
                                referencedTable:
                                    $$ConstructionSitesTableReferences
                                        ._cityIdTable(db),
                                referencedColumn:
                                    $$ConstructionSitesTableReferences
                                        ._cityIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ConstructionSitesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConstructionSitesTable,
      ConstructionSiteRow,
      $$ConstructionSitesTableFilterComposer,
      $$ConstructionSitesTableOrderingComposer,
      $$ConstructionSitesTableAnnotationComposer,
      $$ConstructionSitesTableCreateCompanionBuilder,
      $$ConstructionSitesTableUpdateCompanionBuilder,
      (ConstructionSiteRow, $$ConstructionSitesTableReferences),
      ConstructionSiteRow,
      PrefetchHooks Function({bool cityId})
    >;
typedef $$DemolishedBuildingsTableCreateCompanionBuilder =
    DemolishedBuildingsCompanion Function({
      Value<int> cityId,
      required int placementId,
      required String buildingTypeId,
      required int gridX,
      required int gridY,
      required int placedAtRound,
      required int refund,
      required int population,
    });
typedef $$DemolishedBuildingsTableUpdateCompanionBuilder =
    DemolishedBuildingsCompanion Function({
      Value<int> cityId,
      Value<int> placementId,
      Value<String> buildingTypeId,
      Value<int> gridX,
      Value<int> gridY,
      Value<int> placedAtRound,
      Value<int> refund,
      Value<int> population,
    });

final class $$DemolishedBuildingsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DemolishedBuildingsTable,
          DemolishedBuildingRow
        > {
  $$DemolishedBuildingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CitiesTable _cityIdTable(_$AppDatabase db) => db.cities.createAlias(
    $_aliasNameGenerator(db.demolishedBuildings.cityId, db.cities.id),
  );

  $$CitiesTableProcessedTableManager get cityId {
    final $_column = $_itemColumn<int>('city_id')!;

    final manager = $$CitiesTableTableManager(
      $_db,
      $_db.cities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DemolishedBuildingsTableFilterComposer
    extends Composer<_$AppDatabase, $DemolishedBuildingsTable> {
  $$DemolishedBuildingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get placementId => $composableBuilder(
    column: $table.placementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridX => $composableBuilder(
    column: $table.gridX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridY => $composableBuilder(
    column: $table.gridY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get placedAtRound => $composableBuilder(
    column: $table.placedAtRound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refund => $composableBuilder(
    column: $table.refund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get population => $composableBuilder(
    column: $table.population,
    builder: (column) => ColumnFilters(column),
  );

  $$CitiesTableFilterComposer get cityId {
    final $$CitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableFilterComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DemolishedBuildingsTableOrderingComposer
    extends Composer<_$AppDatabase, $DemolishedBuildingsTable> {
  $$DemolishedBuildingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get placementId => $composableBuilder(
    column: $table.placementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridX => $composableBuilder(
    column: $table.gridX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridY => $composableBuilder(
    column: $table.gridY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get placedAtRound => $composableBuilder(
    column: $table.placedAtRound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refund => $composableBuilder(
    column: $table.refund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get population => $composableBuilder(
    column: $table.population,
    builder: (column) => ColumnOrderings(column),
  );

  $$CitiesTableOrderingComposer get cityId {
    final $$CitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableOrderingComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DemolishedBuildingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemolishedBuildingsTable> {
  $$DemolishedBuildingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get placementId => $composableBuilder(
    column: $table.placementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingTypeId => $composableBuilder(
    column: $table.buildingTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gridX =>
      $composableBuilder(column: $table.gridX, builder: (column) => column);

  GeneratedColumn<int> get gridY =>
      $composableBuilder(column: $table.gridY, builder: (column) => column);

  GeneratedColumn<int> get placedAtRound => $composableBuilder(
    column: $table.placedAtRound,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refund =>
      $composableBuilder(column: $table.refund, builder: (column) => column);

  GeneratedColumn<int> get population => $composableBuilder(
    column: $table.population,
    builder: (column) => column,
  );

  $$CitiesTableAnnotationComposer get cityId {
    final $$CitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cityId,
      referencedTable: $db.cities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.cities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DemolishedBuildingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemolishedBuildingsTable,
          DemolishedBuildingRow,
          $$DemolishedBuildingsTableFilterComposer,
          $$DemolishedBuildingsTableOrderingComposer,
          $$DemolishedBuildingsTableAnnotationComposer,
          $$DemolishedBuildingsTableCreateCompanionBuilder,
          $$DemolishedBuildingsTableUpdateCompanionBuilder,
          (DemolishedBuildingRow, $$DemolishedBuildingsTableReferences),
          DemolishedBuildingRow,
          PrefetchHooks Function({bool cityId})
        > {
  $$DemolishedBuildingsTableTableManager(
    _$AppDatabase db,
    $DemolishedBuildingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemolishedBuildingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DemolishedBuildingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemolishedBuildingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> cityId = const Value.absent(),
                Value<int> placementId = const Value.absent(),
                Value<String> buildingTypeId = const Value.absent(),
                Value<int> gridX = const Value.absent(),
                Value<int> gridY = const Value.absent(),
                Value<int> placedAtRound = const Value.absent(),
                Value<int> refund = const Value.absent(),
                Value<int> population = const Value.absent(),
              }) => DemolishedBuildingsCompanion(
                cityId: cityId,
                placementId: placementId,
                buildingTypeId: buildingTypeId,
                gridX: gridX,
                gridY: gridY,
                placedAtRound: placedAtRound,
                refund: refund,
                population: population,
              ),
          createCompanionCallback:
              ({
                Value<int> cityId = const Value.absent(),
                required int placementId,
                required String buildingTypeId,
                required int gridX,
                required int gridY,
                required int placedAtRound,
                required int refund,
                required int population,
              }) => DemolishedBuildingsCompanion.insert(
                cityId: cityId,
                placementId: placementId,
                buildingTypeId: buildingTypeId,
                gridX: gridX,
                gridY: gridY,
                placedAtRound: placedAtRound,
                refund: refund,
                population: population,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DemolishedBuildingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cityId = false}) {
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
                    if (cityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cityId,
                                referencedTable:
                                    $$DemolishedBuildingsTableReferences
                                        ._cityIdTable(db),
                                referencedColumn:
                                    $$DemolishedBuildingsTableReferences
                                        ._cityIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$DemolishedBuildingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemolishedBuildingsTable,
      DemolishedBuildingRow,
      $$DemolishedBuildingsTableFilterComposer,
      $$DemolishedBuildingsTableOrderingComposer,
      $$DemolishedBuildingsTableAnnotationComposer,
      $$DemolishedBuildingsTableCreateCompanionBuilder,
      $$DemolishedBuildingsTableUpdateCompanionBuilder,
      (DemolishedBuildingRow, $$DemolishedBuildingsTableReferences),
      DemolishedBuildingRow,
      PrefetchHooks Function({bool cityId})
    >;
typedef $$ConceptBandMilestonesTableCreateCompanionBuilder =
    ConceptBandMilestonesCompanion Function({
      required int playerId,
      required String conceptId,
      required int bandIndex,
      required DateTime awardedAt,
      Value<int> rowid,
    });
typedef $$ConceptBandMilestonesTableUpdateCompanionBuilder =
    ConceptBandMilestonesCompanion Function({
      Value<int> playerId,
      Value<String> conceptId,
      Value<int> bandIndex,
      Value<DateTime> awardedAt,
      Value<int> rowid,
    });

final class $$ConceptBandMilestonesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ConceptBandMilestonesTable,
          ConceptBandMilestone
        > {
  $$ConceptBandMilestonesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias(
        $_aliasNameGenerator(db.conceptBandMilestones.playerId, db.players.id),
      );

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConceptBandMilestonesTableFilterComposer
    extends Composer<_$AppDatabase, $ConceptBandMilestonesTable> {
  $$ConceptBandMilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bandIndex => $composableBuilder(
    column: $table.bandIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get awardedAt => $composableBuilder(
    column: $table.awardedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptBandMilestonesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConceptBandMilestonesTable> {
  $$ConceptBandMilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bandIndex => $composableBuilder(
    column: $table.bandIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get awardedAt => $composableBuilder(
    column: $table.awardedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptBandMilestonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConceptBandMilestonesTable> {
  $$ConceptBandMilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<int> get bandIndex =>
      $composableBuilder(column: $table.bandIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get awardedAt =>
      $composableBuilder(column: $table.awardedAt, builder: (column) => column);

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptBandMilestonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConceptBandMilestonesTable,
          ConceptBandMilestone,
          $$ConceptBandMilestonesTableFilterComposer,
          $$ConceptBandMilestonesTableOrderingComposer,
          $$ConceptBandMilestonesTableAnnotationComposer,
          $$ConceptBandMilestonesTableCreateCompanionBuilder,
          $$ConceptBandMilestonesTableUpdateCompanionBuilder,
          (ConceptBandMilestone, $$ConceptBandMilestonesTableReferences),
          ConceptBandMilestone,
          PrefetchHooks Function({bool playerId})
        > {
  $$ConceptBandMilestonesTableTableManager(
    _$AppDatabase db,
    $ConceptBandMilestonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConceptBandMilestonesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ConceptBandMilestonesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ConceptBandMilestonesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> playerId = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<int> bandIndex = const Value.absent(),
                Value<DateTime> awardedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptBandMilestonesCompanion(
                playerId: playerId,
                conceptId: conceptId,
                bandIndex: bandIndex,
                awardedAt: awardedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int playerId,
                required String conceptId,
                required int bandIndex,
                required DateTime awardedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConceptBandMilestonesCompanion.insert(
                playerId: playerId,
                conceptId: conceptId,
                bandIndex: bandIndex,
                awardedAt: awardedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ConceptBandMilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerId = false}) {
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
                    if (playerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playerId,
                                referencedTable:
                                    $$ConceptBandMilestonesTableReferences
                                        ._playerIdTable(db),
                                referencedColumn:
                                    $$ConceptBandMilestonesTableReferences
                                        ._playerIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ConceptBandMilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConceptBandMilestonesTable,
      ConceptBandMilestone,
      $$ConceptBandMilestonesTableFilterComposer,
      $$ConceptBandMilestonesTableOrderingComposer,
      $$ConceptBandMilestonesTableAnnotationComposer,
      $$ConceptBandMilestonesTableCreateCompanionBuilder,
      $$ConceptBandMilestonesTableUpdateCompanionBuilder,
      (ConceptBandMilestone, $$ConceptBandMilestonesTableReferences),
      ConceptBandMilestone,
      PrefetchHooks Function({bool playerId})
    >;
typedef $$StoryBeatStatesTableCreateCompanionBuilder =
    StoryBeatStatesCompanion Function({
      required int playerId,
      required String beatId,
      required String state,
      Value<int?> lastFiredAtRound,
      Value<int> fireCount,
      Value<int?> lifetimeCoinsAtLastFire,
      Value<int?> ackedAtRound,
      Value<int> rowid,
    });
typedef $$StoryBeatStatesTableUpdateCompanionBuilder =
    StoryBeatStatesCompanion Function({
      Value<int> playerId,
      Value<String> beatId,
      Value<String> state,
      Value<int?> lastFiredAtRound,
      Value<int> fireCount,
      Value<int?> lifetimeCoinsAtLastFire,
      Value<int?> ackedAtRound,
      Value<int> rowid,
    });

final class $$StoryBeatStatesTableReferences
    extends
        BaseReferences<_$AppDatabase, $StoryBeatStatesTable, StoryBeatState> {
  $$StoryBeatStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias(
        $_aliasNameGenerator(db.storyBeatStates.playerId, db.players.id),
      );

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StoryBeatStatesTableFilterComposer
    extends Composer<_$AppDatabase, $StoryBeatStatesTable> {
  $$StoryBeatStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get beatId => $composableBuilder(
    column: $table.beatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastFiredAtRound => $composableBuilder(
    column: $table.lastFiredAtRound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fireCount => $composableBuilder(
    column: $table.fireCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lifetimeCoinsAtLastFire => $composableBuilder(
    column: $table.lifetimeCoinsAtLastFire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ackedAtRound => $composableBuilder(
    column: $table.ackedAtRound,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryBeatStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryBeatStatesTable> {
  $$StoryBeatStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get beatId => $composableBuilder(
    column: $table.beatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastFiredAtRound => $composableBuilder(
    column: $table.lastFiredAtRound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fireCount => $composableBuilder(
    column: $table.fireCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lifetimeCoinsAtLastFire => $composableBuilder(
    column: $table.lifetimeCoinsAtLastFire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ackedAtRound => $composableBuilder(
    column: $table.ackedAtRound,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryBeatStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryBeatStatesTable> {
  $$StoryBeatStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get beatId =>
      $composableBuilder(column: $table.beatId, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get lastFiredAtRound => $composableBuilder(
    column: $table.lastFiredAtRound,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fireCount =>
      $composableBuilder(column: $table.fireCount, builder: (column) => column);

  GeneratedColumn<int> get lifetimeCoinsAtLastFire => $composableBuilder(
    column: $table.lifetimeCoinsAtLastFire,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ackedAtRound => $composableBuilder(
    column: $table.ackedAtRound,
    builder: (column) => column,
  );

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryBeatStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoryBeatStatesTable,
          StoryBeatState,
          $$StoryBeatStatesTableFilterComposer,
          $$StoryBeatStatesTableOrderingComposer,
          $$StoryBeatStatesTableAnnotationComposer,
          $$StoryBeatStatesTableCreateCompanionBuilder,
          $$StoryBeatStatesTableUpdateCompanionBuilder,
          (StoryBeatState, $$StoryBeatStatesTableReferences),
          StoryBeatState,
          PrefetchHooks Function({bool playerId})
        > {
  $$StoryBeatStatesTableTableManager(
    _$AppDatabase db,
    $StoryBeatStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryBeatStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryBeatStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryBeatStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> playerId = const Value.absent(),
                Value<String> beatId = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> lastFiredAtRound = const Value.absent(),
                Value<int> fireCount = const Value.absent(),
                Value<int?> lifetimeCoinsAtLastFire = const Value.absent(),
                Value<int?> ackedAtRound = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoryBeatStatesCompanion(
                playerId: playerId,
                beatId: beatId,
                state: state,
                lastFiredAtRound: lastFiredAtRound,
                fireCount: fireCount,
                lifetimeCoinsAtLastFire: lifetimeCoinsAtLastFire,
                ackedAtRound: ackedAtRound,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int playerId,
                required String beatId,
                required String state,
                Value<int?> lastFiredAtRound = const Value.absent(),
                Value<int> fireCount = const Value.absent(),
                Value<int?> lifetimeCoinsAtLastFire = const Value.absent(),
                Value<int?> ackedAtRound = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoryBeatStatesCompanion.insert(
                playerId: playerId,
                beatId: beatId,
                state: state,
                lastFiredAtRound: lastFiredAtRound,
                fireCount: fireCount,
                lifetimeCoinsAtLastFire: lifetimeCoinsAtLastFire,
                ackedAtRound: ackedAtRound,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StoryBeatStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerId = false}) {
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
                    if (playerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playerId,
                                referencedTable:
                                    $$StoryBeatStatesTableReferences
                                        ._playerIdTable(db),
                                referencedColumn:
                                    $$StoryBeatStatesTableReferences
                                        ._playerIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$StoryBeatStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoryBeatStatesTable,
      StoryBeatState,
      $$StoryBeatStatesTableFilterComposer,
      $$StoryBeatStatesTableOrderingComposer,
      $$StoryBeatStatesTableAnnotationComposer,
      $$StoryBeatStatesTableCreateCompanionBuilder,
      $$StoryBeatStatesTableUpdateCompanionBuilder,
      (StoryBeatState, $$StoryBeatStatesTableReferences),
      StoryBeatState,
      PrefetchHooks Function({bool playerId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> ttsEnabled,
      Value<String?> datasetFingerprint,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> ttsEnabled,
      Value<String?> datasetFingerprint,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<bool> get ttsEnabled => $composableBuilder(
    column: $table.ttsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datasetFingerprint => $composableBuilder(
    column: $table.datasetFingerprint,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get ttsEnabled => $composableBuilder(
    column: $table.ttsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datasetFingerprint => $composableBuilder(
    column: $table.datasetFingerprint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get ttsEnabled => $composableBuilder(
    column: $table.ttsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get datasetFingerprint => $composableBuilder(
    column: $table.datasetFingerprint,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> ttsEnabled = const Value.absent(),
                Value<String?> datasetFingerprint = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                ttsEnabled: ttsEnabled,
                datasetFingerprint: datasetFingerprint,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> ttsEnabled = const Value.absent(),
                Value<String?> datasetFingerprint = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                ttsEnabled: ttsEnabled,
                datasetFingerprint: datasetFingerprint,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$ConceptProficienciesTableTableManager get conceptProficiencies =>
      $$ConceptProficienciesTableTableManager(_db, _db.conceptProficiencies);
  $$IntroducedConceptsTableTableManager get introducedConcepts =>
      $$IntroducedConceptsTableTableManager(_db, _db.introducedConcepts);
  $$ConceptsTableTableManager get concepts =>
      $$ConceptsTableTableManager(_db, _db.concepts);
  $$DatasetQuestionsTableTableManager get datasetQuestions =>
      $$DatasetQuestionsTableTableManager(_db, _db.datasetQuestions);
  $$CitiesTableTableManager get cities =>
      $$CitiesTableTableManager(_db, _db.cities);
  $$OwnedLandBlocksTableTableManager get ownedLandBlocks =>
      $$OwnedLandBlocksTableTableManager(_db, _db.ownedLandBlocks);
  $$BuildingPlacementsTableTableManager get buildingPlacements =>
      $$BuildingPlacementsTableTableManager(_db, _db.buildingPlacements);
  $$ConstructionSitesTableTableManager get constructionSites =>
      $$ConstructionSitesTableTableManager(_db, _db.constructionSites);
  $$DemolishedBuildingsTableTableManager get demolishedBuildings =>
      $$DemolishedBuildingsTableTableManager(_db, _db.demolishedBuildings);
  $$ConceptBandMilestonesTableTableManager get conceptBandMilestones =>
      $$ConceptBandMilestonesTableTableManager(_db, _db.conceptBandMilestones);
  $$StoryBeatStatesTableTableManager get storyBeatStates =>
      $$StoryBeatStatesTableTableManager(_db, _db.storyBeatStates);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
