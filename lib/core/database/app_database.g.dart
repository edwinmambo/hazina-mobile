// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedGroupsTable extends CachedGroups
    with TableInfo<$CachedGroupsTable, CachedGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedGroupsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KES'),
  );
  static const VerificationMeta _enableLoansMeta = const VerificationMeta(
    'enableLoans',
  );
  @override
  late final GeneratedColumn<bool> enableLoans = GeneratedColumn<bool>(
    'enable_loans',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enable_loans" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _inviteCodeMeta = const VerificationMeta(
    'inviteCode',
  );
  @override
  late final GeneratedColumn<String> inviteCode = GeneratedColumn<String>(
    'invite_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _myRoleMeta = const VerificationMeta('myRole');
  @override
  late final GeneratedColumn<String> myRole = GeneratedColumn<String>(
    'my_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _myMembershipIdMeta = const VerificationMeta(
    'myMembershipId',
  );
  @override
  late final GeneratedColumn<String> myMembershipId = GeneratedColumn<String>(
    'my_membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberCountMeta = const VerificationMeta(
    'memberCount',
  );
  @override
  late final GeneratedColumn<int> memberCount = GeneratedColumn<int>(
    'member_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _poolBalanceMeta = const VerificationMeta(
    'poolBalance',
  );
  @override
  late final GeneratedColumn<String> poolBalance = GeneratedColumn<String>(
    'pool_balance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _totalSavingsMeta = const VerificationMeta(
    'totalSavings',
  );
  @override
  late final GeneratedColumn<String> totalSavings = GeneratedColumn<String>(
    'total_savings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _activeLoansPrincipalMeta =
      const VerificationMeta('activeLoansPrincipal');
  @override
  late final GeneratedColumn<String> activeLoansPrincipal =
      GeneratedColumn<String>(
        'active_loans_principal',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('0.00'),
      );
  static const VerificationMeta _contributionAmountMeta =
      const VerificationMeta('contributionAmount');
  @override
  late final GeneratedColumn<String> contributionAmount =
      GeneratedColumn<String>(
        'contribution_amount',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('1000.00'),
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    currency,
    enableLoans,
    inviteCode,
    myRole,
    myMembershipId,
    memberCount,
    poolBalance,
    totalSavings,
    activeLoansPrincipal,
    contributionAmount,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedGroup> instance, {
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
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('enable_loans')) {
      context.handle(
        _enableLoansMeta,
        enableLoans.isAcceptableOrUnknown(
          data['enable_loans']!,
          _enableLoansMeta,
        ),
      );
    }
    if (data.containsKey('invite_code')) {
      context.handle(
        _inviteCodeMeta,
        inviteCode.isAcceptableOrUnknown(data['invite_code']!, _inviteCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_inviteCodeMeta);
    }
    if (data.containsKey('my_role')) {
      context.handle(
        _myRoleMeta,
        myRole.isAcceptableOrUnknown(data['my_role']!, _myRoleMeta),
      );
    } else if (isInserting) {
      context.missing(_myRoleMeta);
    }
    if (data.containsKey('my_membership_id')) {
      context.handle(
        _myMembershipIdMeta,
        myMembershipId.isAcceptableOrUnknown(
          data['my_membership_id']!,
          _myMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_myMembershipIdMeta);
    }
    if (data.containsKey('member_count')) {
      context.handle(
        _memberCountMeta,
        memberCount.isAcceptableOrUnknown(
          data['member_count']!,
          _memberCountMeta,
        ),
      );
    }
    if (data.containsKey('pool_balance')) {
      context.handle(
        _poolBalanceMeta,
        poolBalance.isAcceptableOrUnknown(
          data['pool_balance']!,
          _poolBalanceMeta,
        ),
      );
    }
    if (data.containsKey('total_savings')) {
      context.handle(
        _totalSavingsMeta,
        totalSavings.isAcceptableOrUnknown(
          data['total_savings']!,
          _totalSavingsMeta,
        ),
      );
    }
    if (data.containsKey('active_loans_principal')) {
      context.handle(
        _activeLoansPrincipalMeta,
        activeLoansPrincipal.isAcceptableOrUnknown(
          data['active_loans_principal']!,
          _activeLoansPrincipalMeta,
        ),
      );
    }
    if (data.containsKey('contribution_amount')) {
      context.handle(
        _contributionAmountMeta,
        contributionAmount.isAcceptableOrUnknown(
          data['contribution_amount']!,
          _contributionAmountMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      enableLoans: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_loans'],
      )!,
      inviteCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invite_code'],
      )!,
      myRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_role'],
      )!,
      myMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_membership_id'],
      )!,
      memberCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_count'],
      )!,
      poolBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pool_balance'],
      )!,
      totalSavings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}total_savings'],
      )!,
      activeLoansPrincipal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_loans_principal'],
      )!,
      contributionAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contribution_amount'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedGroupsTable createAlias(String alias) {
    return $CachedGroupsTable(attachedDatabase, alias);
  }
}

class CachedGroup extends DataClass implements Insertable<CachedGroup> {
  final String id;
  final String name;
  final String currency;
  final bool enableLoans;
  final String inviteCode;
  final String myRole;
  final String myMembershipId;
  final int memberCount;
  final String poolBalance;
  final String totalSavings;
  final String activeLoansPrincipal;
  final String contributionAmount;
  final DateTime updatedAt;
  const CachedGroup({
    required this.id,
    required this.name,
    required this.currency,
    required this.enableLoans,
    required this.inviteCode,
    required this.myRole,
    required this.myMembershipId,
    required this.memberCount,
    required this.poolBalance,
    required this.totalSavings,
    required this.activeLoansPrincipal,
    required this.contributionAmount,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['currency'] = Variable<String>(currency);
    map['enable_loans'] = Variable<bool>(enableLoans);
    map['invite_code'] = Variable<String>(inviteCode);
    map['my_role'] = Variable<String>(myRole);
    map['my_membership_id'] = Variable<String>(myMembershipId);
    map['member_count'] = Variable<int>(memberCount);
    map['pool_balance'] = Variable<String>(poolBalance);
    map['total_savings'] = Variable<String>(totalSavings);
    map['active_loans_principal'] = Variable<String>(activeLoansPrincipal);
    map['contribution_amount'] = Variable<String>(contributionAmount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedGroupsCompanion toCompanion(bool nullToAbsent) {
    return CachedGroupsCompanion(
      id: Value(id),
      name: Value(name),
      currency: Value(currency),
      enableLoans: Value(enableLoans),
      inviteCode: Value(inviteCode),
      myRole: Value(myRole),
      myMembershipId: Value(myMembershipId),
      memberCount: Value(memberCount),
      poolBalance: Value(poolBalance),
      totalSavings: Value(totalSavings),
      activeLoansPrincipal: Value(activeLoansPrincipal),
      contributionAmount: Value(contributionAmount),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedGroup(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      currency: serializer.fromJson<String>(json['currency']),
      enableLoans: serializer.fromJson<bool>(json['enableLoans']),
      inviteCode: serializer.fromJson<String>(json['inviteCode']),
      myRole: serializer.fromJson<String>(json['myRole']),
      myMembershipId: serializer.fromJson<String>(json['myMembershipId']),
      memberCount: serializer.fromJson<int>(json['memberCount']),
      poolBalance: serializer.fromJson<String>(json['poolBalance']),
      totalSavings: serializer.fromJson<String>(json['totalSavings']),
      activeLoansPrincipal: serializer.fromJson<String>(
        json['activeLoansPrincipal'],
      ),
      contributionAmount: serializer.fromJson<String>(
        json['contributionAmount'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'currency': serializer.toJson<String>(currency),
      'enableLoans': serializer.toJson<bool>(enableLoans),
      'inviteCode': serializer.toJson<String>(inviteCode),
      'myRole': serializer.toJson<String>(myRole),
      'myMembershipId': serializer.toJson<String>(myMembershipId),
      'memberCount': serializer.toJson<int>(memberCount),
      'poolBalance': serializer.toJson<String>(poolBalance),
      'totalSavings': serializer.toJson<String>(totalSavings),
      'activeLoansPrincipal': serializer.toJson<String>(activeLoansPrincipal),
      'contributionAmount': serializer.toJson<String>(contributionAmount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedGroup copyWith({
    String? id,
    String? name,
    String? currency,
    bool? enableLoans,
    String? inviteCode,
    String? myRole,
    String? myMembershipId,
    int? memberCount,
    String? poolBalance,
    String? totalSavings,
    String? activeLoansPrincipal,
    String? contributionAmount,
    DateTime? updatedAt,
  }) => CachedGroup(
    id: id ?? this.id,
    name: name ?? this.name,
    currency: currency ?? this.currency,
    enableLoans: enableLoans ?? this.enableLoans,
    inviteCode: inviteCode ?? this.inviteCode,
    myRole: myRole ?? this.myRole,
    myMembershipId: myMembershipId ?? this.myMembershipId,
    memberCount: memberCount ?? this.memberCount,
    poolBalance: poolBalance ?? this.poolBalance,
    totalSavings: totalSavings ?? this.totalSavings,
    activeLoansPrincipal: activeLoansPrincipal ?? this.activeLoansPrincipal,
    contributionAmount: contributionAmount ?? this.contributionAmount,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedGroup copyWithCompanion(CachedGroupsCompanion data) {
    return CachedGroup(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      currency: data.currency.present ? data.currency.value : this.currency,
      enableLoans: data.enableLoans.present
          ? data.enableLoans.value
          : this.enableLoans,
      inviteCode: data.inviteCode.present
          ? data.inviteCode.value
          : this.inviteCode,
      myRole: data.myRole.present ? data.myRole.value : this.myRole,
      myMembershipId: data.myMembershipId.present
          ? data.myMembershipId.value
          : this.myMembershipId,
      memberCount: data.memberCount.present
          ? data.memberCount.value
          : this.memberCount,
      poolBalance: data.poolBalance.present
          ? data.poolBalance.value
          : this.poolBalance,
      totalSavings: data.totalSavings.present
          ? data.totalSavings.value
          : this.totalSavings,
      activeLoansPrincipal: data.activeLoansPrincipal.present
          ? data.activeLoansPrincipal.value
          : this.activeLoansPrincipal,
      contributionAmount: data.contributionAmount.present
          ? data.contributionAmount.value
          : this.contributionAmount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedGroup(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('enableLoans: $enableLoans, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('myRole: $myRole, ')
          ..write('myMembershipId: $myMembershipId, ')
          ..write('memberCount: $memberCount, ')
          ..write('poolBalance: $poolBalance, ')
          ..write('totalSavings: $totalSavings, ')
          ..write('activeLoansPrincipal: $activeLoansPrincipal, ')
          ..write('contributionAmount: $contributionAmount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    currency,
    enableLoans,
    inviteCode,
    myRole,
    myMembershipId,
    memberCount,
    poolBalance,
    totalSavings,
    activeLoansPrincipal,
    contributionAmount,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedGroup &&
          other.id == this.id &&
          other.name == this.name &&
          other.currency == this.currency &&
          other.enableLoans == this.enableLoans &&
          other.inviteCode == this.inviteCode &&
          other.myRole == this.myRole &&
          other.myMembershipId == this.myMembershipId &&
          other.memberCount == this.memberCount &&
          other.poolBalance == this.poolBalance &&
          other.totalSavings == this.totalSavings &&
          other.activeLoansPrincipal == this.activeLoansPrincipal &&
          other.contributionAmount == this.contributionAmount &&
          other.updatedAt == this.updatedAt);
}

class CachedGroupsCompanion extends UpdateCompanion<CachedGroup> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> currency;
  final Value<bool> enableLoans;
  final Value<String> inviteCode;
  final Value<String> myRole;
  final Value<String> myMembershipId;
  final Value<int> memberCount;
  final Value<String> poolBalance;
  final Value<String> totalSavings;
  final Value<String> activeLoansPrincipal;
  final Value<String> contributionAmount;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.currency = const Value.absent(),
    this.enableLoans = const Value.absent(),
    this.inviteCode = const Value.absent(),
    this.myRole = const Value.absent(),
    this.myMembershipId = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.poolBalance = const Value.absent(),
    this.totalSavings = const Value.absent(),
    this.activeLoansPrincipal = const Value.absent(),
    this.contributionAmount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedGroupsCompanion.insert({
    required String id,
    required String name,
    this.currency = const Value.absent(),
    this.enableLoans = const Value.absent(),
    required String inviteCode,
    required String myRole,
    required String myMembershipId,
    this.memberCount = const Value.absent(),
    this.poolBalance = const Value.absent(),
    this.totalSavings = const Value.absent(),
    this.activeLoansPrincipal = const Value.absent(),
    this.contributionAmount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       inviteCode = Value(inviteCode),
       myRole = Value(myRole),
       myMembershipId = Value(myMembershipId);
  static Insertable<CachedGroup> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? currency,
    Expression<bool>? enableLoans,
    Expression<String>? inviteCode,
    Expression<String>? myRole,
    Expression<String>? myMembershipId,
    Expression<int>? memberCount,
    Expression<String>? poolBalance,
    Expression<String>? totalSavings,
    Expression<String>? activeLoansPrincipal,
    Expression<String>? contributionAmount,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (currency != null) 'currency': currency,
      if (enableLoans != null) 'enable_loans': enableLoans,
      if (inviteCode != null) 'invite_code': inviteCode,
      if (myRole != null) 'my_role': myRole,
      if (myMembershipId != null) 'my_membership_id': myMembershipId,
      if (memberCount != null) 'member_count': memberCount,
      if (poolBalance != null) 'pool_balance': poolBalance,
      if (totalSavings != null) 'total_savings': totalSavings,
      if (activeLoansPrincipal != null)
        'active_loans_principal': activeLoansPrincipal,
      if (contributionAmount != null) 'contribution_amount': contributionAmount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? currency,
    Value<bool>? enableLoans,
    Value<String>? inviteCode,
    Value<String>? myRole,
    Value<String>? myMembershipId,
    Value<int>? memberCount,
    Value<String>? poolBalance,
    Value<String>? totalSavings,
    Value<String>? activeLoansPrincipal,
    Value<String>? contributionAmount,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      enableLoans: enableLoans ?? this.enableLoans,
      inviteCode: inviteCode ?? this.inviteCode,
      myRole: myRole ?? this.myRole,
      myMembershipId: myMembershipId ?? this.myMembershipId,
      memberCount: memberCount ?? this.memberCount,
      poolBalance: poolBalance ?? this.poolBalance,
      totalSavings: totalSavings ?? this.totalSavings,
      activeLoansPrincipal: activeLoansPrincipal ?? this.activeLoansPrincipal,
      contributionAmount: contributionAmount ?? this.contributionAmount,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (enableLoans.present) {
      map['enable_loans'] = Variable<bool>(enableLoans.value);
    }
    if (inviteCode.present) {
      map['invite_code'] = Variable<String>(inviteCode.value);
    }
    if (myRole.present) {
      map['my_role'] = Variable<String>(myRole.value);
    }
    if (myMembershipId.present) {
      map['my_membership_id'] = Variable<String>(myMembershipId.value);
    }
    if (memberCount.present) {
      map['member_count'] = Variable<int>(memberCount.value);
    }
    if (poolBalance.present) {
      map['pool_balance'] = Variable<String>(poolBalance.value);
    }
    if (totalSavings.present) {
      map['total_savings'] = Variable<String>(totalSavings.value);
    }
    if (activeLoansPrincipal.present) {
      map['active_loans_principal'] = Variable<String>(
        activeLoansPrincipal.value,
      );
    }
    if (contributionAmount.present) {
      map['contribution_amount'] = Variable<String>(contributionAmount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('enableLoans: $enableLoans, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('myRole: $myRole, ')
          ..write('myMembershipId: $myMembershipId, ')
          ..write('memberCount: $memberCount, ')
          ..write('poolBalance: $poolBalance, ')
          ..write('totalSavings: $totalSavings, ')
          ..write('activeLoansPrincipal: $activeLoansPrincipal, ')
          ..write('contributionAmount: $contributionAmount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedRulesTable extends CachedRules
    with TableInfo<$CachedRulesTable, CachedRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MONTHLY'),
  );
  static const VerificationMeta _isMandatoryMeta = const VerificationMeta(
    'isMandatory',
  );
  @override
  late final GeneratedColumn<bool> isMandatory = GeneratedColumn<bool>(
    'is_mandatory',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mandatory" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isMerryGoRoundMeta = const VerificationMeta(
    'isMerryGoRound',
  );
  @override
  late final GeneratedColumn<bool> isMerryGoRound = GeneratedColumn<bool>(
    'is_merry_go_round',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_merry_go_round" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isOptInLockedMeta = const VerificationMeta(
    'isOptInLocked',
  );
  @override
  late final GeneratedColumn<bool> isOptInLocked = GeneratedColumn<bool>(
    'is_opt_in_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_opt_in_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isParticipatingMeta = const VerificationMeta(
    'isParticipating',
  );
  @override
  late final GeneratedColumn<bool> isParticipating = GeneratedColumn<bool>(
    'is_participating',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_participating" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _myPeriodContributedMeta =
      const VerificationMeta('myPeriodContributed');
  @override
  late final GeneratedColumn<String> myPeriodContributed =
      GeneratedColumn<String>(
        'my_period_contributed',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('0.00'),
      );
  static const VerificationMeta _myTotalContributedMeta =
      const VerificationMeta('myTotalContributed');
  @override
  late final GeneratedColumn<String> myTotalContributed =
      GeneratedColumn<String>(
        'my_total_contributed',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('0.00'),
      );
  static const VerificationMeta _myStatusMeta = const VerificationMeta(
    'myStatus',
  );
  @override
  late final GeneratedColumn<String> myStatus = GeneratedColumn<String>(
    'my_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PENDING'),
  );
  static const VerificationMeta _participantCountMeta = const VerificationMeta(
    'participantCount',
  );
  @override
  late final GeneratedColumn<int> participantCount = GeneratedColumn<int>(
    'participant_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expectedPerRoundMeta = const VerificationMeta(
    'expectedPerRound',
  );
  @override
  late final GeneratedColumn<String> expectedPerRound = GeneratedColumn<String>(
    'expected_per_round',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _currentPeriodCollectedMeta =
      const VerificationMeta('currentPeriodCollected');
  @override
  late final GeneratedColumn<String> currentPeriodCollected =
      GeneratedColumn<String>(
        'current_period_collected',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('0.00'),
      );
  static const VerificationMeta _totalHandsMeta = const VerificationMeta(
    'totalHands',
  );
  @override
  late final GeneratedColumn<int> totalHands = GeneratedColumn<int>(
    'total_hands',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueDayOfMonthMeta = const VerificationMeta(
    'dueDayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dueDayOfMonth = GeneratedColumn<int>(
    'due_day_of_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gracePeriodDaysMeta = const VerificationMeta(
    'gracePeriodDays',
  );
  @override
  late final GeneratedColumn<int> gracePeriodDays = GeneratedColumn<int>(
    'grace_period_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lateFineAmountMeta = const VerificationMeta(
    'lateFineAmount',
  );
  @override
  late final GeneratedColumn<String> lateFineAmount = GeneratedColumn<String>(
    'late_fine_amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _whatsappSummaryMeta = const VerificationMeta(
    'whatsappSummary',
  );
  @override
  late final GeneratedColumn<String> whatsappSummary = GeneratedColumn<String>(
    'whatsapp_summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _memberContributionsJsonMeta =
      const VerificationMeta('memberContributionsJson');
  @override
  late final GeneratedColumn<String> memberContributionsJson =
      GeneratedColumn<String>(
        'member_contributions_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _slotsJsonMeta = const VerificationMeta(
    'slotsJson',
  );
  @override
  late final GeneratedColumn<String> slotsJson = GeneratedColumn<String>(
    'slots_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    name,
    description,
    amount,
    frequency,
    isMandatory,
    isMerryGoRound,
    isOptInLocked,
    isParticipating,
    myPeriodContributed,
    myTotalContributed,
    myStatus,
    participantCount,
    expectedPerRound,
    currentPeriodCollected,
    totalHands,
    dueDayOfMonth,
    gracePeriodDays,
    lateFineAmount,
    whatsappSummary,
    memberContributionsJson,
    slotsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    }
    if (data.containsKey('is_mandatory')) {
      context.handle(
        _isMandatoryMeta,
        isMandatory.isAcceptableOrUnknown(
          data['is_mandatory']!,
          _isMandatoryMeta,
        ),
      );
    }
    if (data.containsKey('is_merry_go_round')) {
      context.handle(
        _isMerryGoRoundMeta,
        isMerryGoRound.isAcceptableOrUnknown(
          data['is_merry_go_round']!,
          _isMerryGoRoundMeta,
        ),
      );
    }
    if (data.containsKey('is_opt_in_locked')) {
      context.handle(
        _isOptInLockedMeta,
        isOptInLocked.isAcceptableOrUnknown(
          data['is_opt_in_locked']!,
          _isOptInLockedMeta,
        ),
      );
    }
    if (data.containsKey('is_participating')) {
      context.handle(
        _isParticipatingMeta,
        isParticipating.isAcceptableOrUnknown(
          data['is_participating']!,
          _isParticipatingMeta,
        ),
      );
    }
    if (data.containsKey('my_period_contributed')) {
      context.handle(
        _myPeriodContributedMeta,
        myPeriodContributed.isAcceptableOrUnknown(
          data['my_period_contributed']!,
          _myPeriodContributedMeta,
        ),
      );
    }
    if (data.containsKey('my_total_contributed')) {
      context.handle(
        _myTotalContributedMeta,
        myTotalContributed.isAcceptableOrUnknown(
          data['my_total_contributed']!,
          _myTotalContributedMeta,
        ),
      );
    }
    if (data.containsKey('my_status')) {
      context.handle(
        _myStatusMeta,
        myStatus.isAcceptableOrUnknown(data['my_status']!, _myStatusMeta),
      );
    }
    if (data.containsKey('participant_count')) {
      context.handle(
        _participantCountMeta,
        participantCount.isAcceptableOrUnknown(
          data['participant_count']!,
          _participantCountMeta,
        ),
      );
    }
    if (data.containsKey('expected_per_round')) {
      context.handle(
        _expectedPerRoundMeta,
        expectedPerRound.isAcceptableOrUnknown(
          data['expected_per_round']!,
          _expectedPerRoundMeta,
        ),
      );
    }
    if (data.containsKey('current_period_collected')) {
      context.handle(
        _currentPeriodCollectedMeta,
        currentPeriodCollected.isAcceptableOrUnknown(
          data['current_period_collected']!,
          _currentPeriodCollectedMeta,
        ),
      );
    }
    if (data.containsKey('total_hands')) {
      context.handle(
        _totalHandsMeta,
        totalHands.isAcceptableOrUnknown(data['total_hands']!, _totalHandsMeta),
      );
    }
    if (data.containsKey('due_day_of_month')) {
      context.handle(
        _dueDayOfMonthMeta,
        dueDayOfMonth.isAcceptableOrUnknown(
          data['due_day_of_month']!,
          _dueDayOfMonthMeta,
        ),
      );
    }
    if (data.containsKey('grace_period_days')) {
      context.handle(
        _gracePeriodDaysMeta,
        gracePeriodDays.isAcceptableOrUnknown(
          data['grace_period_days']!,
          _gracePeriodDaysMeta,
        ),
      );
    }
    if (data.containsKey('late_fine_amount')) {
      context.handle(
        _lateFineAmountMeta,
        lateFineAmount.isAcceptableOrUnknown(
          data['late_fine_amount']!,
          _lateFineAmountMeta,
        ),
      );
    }
    if (data.containsKey('whatsapp_summary')) {
      context.handle(
        _whatsappSummaryMeta,
        whatsappSummary.isAcceptableOrUnknown(
          data['whatsapp_summary']!,
          _whatsappSummaryMeta,
        ),
      );
    }
    if (data.containsKey('member_contributions_json')) {
      context.handle(
        _memberContributionsJsonMeta,
        memberContributionsJson.isAcceptableOrUnknown(
          data['member_contributions_json']!,
          _memberContributionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('slots_json')) {
      context.handle(
        _slotsJsonMeta,
        slotsJson.isAcceptableOrUnknown(data['slots_json']!, _slotsJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      isMandatory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mandatory'],
      )!,
      isMerryGoRound: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_merry_go_round'],
      )!,
      isOptInLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_opt_in_locked'],
      )!,
      isParticipating: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_participating'],
      )!,
      myPeriodContributed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_period_contributed'],
      )!,
      myTotalContributed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_total_contributed'],
      )!,
      myStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_status'],
      )!,
      participantCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}participant_count'],
      )!,
      expectedPerRound: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_per_round'],
      )!,
      currentPeriodCollected: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_period_collected'],
      )!,
      totalHands: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_hands'],
      )!,
      dueDayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day_of_month'],
      ),
      gracePeriodDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grace_period_days'],
      )!,
      lateFineAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}late_fine_amount'],
      )!,
      whatsappSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}whatsapp_summary'],
      )!,
      memberContributionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_contributions_json'],
      )!,
      slotsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slots_json'],
      )!,
    );
  }

  @override
  $CachedRulesTable createAlias(String alias) {
    return $CachedRulesTable(attachedDatabase, alias);
  }
}

class CachedRule extends DataClass implements Insertable<CachedRule> {
  final String id;
  final String groupId;
  final String name;
  final String? description;
  final String amount;
  final String frequency;
  final bool isMandatory;
  final bool isMerryGoRound;
  final bool isOptInLocked;
  final bool isParticipating;
  final String myPeriodContributed;
  final String myTotalContributed;
  final String myStatus;
  final int participantCount;
  final String expectedPerRound;
  final String currentPeriodCollected;
  final int totalHands;
  final int? dueDayOfMonth;
  final int gracePeriodDays;
  final String lateFineAmount;
  final String whatsappSummary;
  final String memberContributionsJson;
  final String slotsJson;
  const CachedRule({
    required this.id,
    required this.groupId,
    required this.name,
    this.description,
    required this.amount,
    required this.frequency,
    required this.isMandatory,
    required this.isMerryGoRound,
    required this.isOptInLocked,
    required this.isParticipating,
    required this.myPeriodContributed,
    required this.myTotalContributed,
    required this.myStatus,
    required this.participantCount,
    required this.expectedPerRound,
    required this.currentPeriodCollected,
    required this.totalHands,
    this.dueDayOfMonth,
    required this.gracePeriodDays,
    required this.lateFineAmount,
    required this.whatsappSummary,
    required this.memberContributionsJson,
    required this.slotsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['amount'] = Variable<String>(amount);
    map['frequency'] = Variable<String>(frequency);
    map['is_mandatory'] = Variable<bool>(isMandatory);
    map['is_merry_go_round'] = Variable<bool>(isMerryGoRound);
    map['is_opt_in_locked'] = Variable<bool>(isOptInLocked);
    map['is_participating'] = Variable<bool>(isParticipating);
    map['my_period_contributed'] = Variable<String>(myPeriodContributed);
    map['my_total_contributed'] = Variable<String>(myTotalContributed);
    map['my_status'] = Variable<String>(myStatus);
    map['participant_count'] = Variable<int>(participantCount);
    map['expected_per_round'] = Variable<String>(expectedPerRound);
    map['current_period_collected'] = Variable<String>(currentPeriodCollected);
    map['total_hands'] = Variable<int>(totalHands);
    if (!nullToAbsent || dueDayOfMonth != null) {
      map['due_day_of_month'] = Variable<int>(dueDayOfMonth);
    }
    map['grace_period_days'] = Variable<int>(gracePeriodDays);
    map['late_fine_amount'] = Variable<String>(lateFineAmount);
    map['whatsapp_summary'] = Variable<String>(whatsappSummary);
    map['member_contributions_json'] = Variable<String>(
      memberContributionsJson,
    );
    map['slots_json'] = Variable<String>(slotsJson);
    return map;
  }

  CachedRulesCompanion toCompanion(bool nullToAbsent) {
    return CachedRulesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      amount: Value(amount),
      frequency: Value(frequency),
      isMandatory: Value(isMandatory),
      isMerryGoRound: Value(isMerryGoRound),
      isOptInLocked: Value(isOptInLocked),
      isParticipating: Value(isParticipating),
      myPeriodContributed: Value(myPeriodContributed),
      myTotalContributed: Value(myTotalContributed),
      myStatus: Value(myStatus),
      participantCount: Value(participantCount),
      expectedPerRound: Value(expectedPerRound),
      currentPeriodCollected: Value(currentPeriodCollected),
      totalHands: Value(totalHands),
      dueDayOfMonth: dueDayOfMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDayOfMonth),
      gracePeriodDays: Value(gracePeriodDays),
      lateFineAmount: Value(lateFineAmount),
      whatsappSummary: Value(whatsappSummary),
      memberContributionsJson: Value(memberContributionsJson),
      slotsJson: Value(slotsJson),
    );
  }

  factory CachedRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRule(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      amount: serializer.fromJson<String>(json['amount']),
      frequency: serializer.fromJson<String>(json['frequency']),
      isMandatory: serializer.fromJson<bool>(json['isMandatory']),
      isMerryGoRound: serializer.fromJson<bool>(json['isMerryGoRound']),
      isOptInLocked: serializer.fromJson<bool>(json['isOptInLocked']),
      isParticipating: serializer.fromJson<bool>(json['isParticipating']),
      myPeriodContributed: serializer.fromJson<String>(
        json['myPeriodContributed'],
      ),
      myTotalContributed: serializer.fromJson<String>(
        json['myTotalContributed'],
      ),
      myStatus: serializer.fromJson<String>(json['myStatus']),
      participantCount: serializer.fromJson<int>(json['participantCount']),
      expectedPerRound: serializer.fromJson<String>(json['expectedPerRound']),
      currentPeriodCollected: serializer.fromJson<String>(
        json['currentPeriodCollected'],
      ),
      totalHands: serializer.fromJson<int>(json['totalHands']),
      dueDayOfMonth: serializer.fromJson<int?>(json['dueDayOfMonth']),
      gracePeriodDays: serializer.fromJson<int>(json['gracePeriodDays']),
      lateFineAmount: serializer.fromJson<String>(json['lateFineAmount']),
      whatsappSummary: serializer.fromJson<String>(json['whatsappSummary']),
      memberContributionsJson: serializer.fromJson<String>(
        json['memberContributionsJson'],
      ),
      slotsJson: serializer.fromJson<String>(json['slotsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'amount': serializer.toJson<String>(amount),
      'frequency': serializer.toJson<String>(frequency),
      'isMandatory': serializer.toJson<bool>(isMandatory),
      'isMerryGoRound': serializer.toJson<bool>(isMerryGoRound),
      'isOptInLocked': serializer.toJson<bool>(isOptInLocked),
      'isParticipating': serializer.toJson<bool>(isParticipating),
      'myPeriodContributed': serializer.toJson<String>(myPeriodContributed),
      'myTotalContributed': serializer.toJson<String>(myTotalContributed),
      'myStatus': serializer.toJson<String>(myStatus),
      'participantCount': serializer.toJson<int>(participantCount),
      'expectedPerRound': serializer.toJson<String>(expectedPerRound),
      'currentPeriodCollected': serializer.toJson<String>(
        currentPeriodCollected,
      ),
      'totalHands': serializer.toJson<int>(totalHands),
      'dueDayOfMonth': serializer.toJson<int?>(dueDayOfMonth),
      'gracePeriodDays': serializer.toJson<int>(gracePeriodDays),
      'lateFineAmount': serializer.toJson<String>(lateFineAmount),
      'whatsappSummary': serializer.toJson<String>(whatsappSummary),
      'memberContributionsJson': serializer.toJson<String>(
        memberContributionsJson,
      ),
      'slotsJson': serializer.toJson<String>(slotsJson),
    };
  }

  CachedRule copyWith({
    String? id,
    String? groupId,
    String? name,
    Value<String?> description = const Value.absent(),
    String? amount,
    String? frequency,
    bool? isMandatory,
    bool? isMerryGoRound,
    bool? isOptInLocked,
    bool? isParticipating,
    String? myPeriodContributed,
    String? myTotalContributed,
    String? myStatus,
    int? participantCount,
    String? expectedPerRound,
    String? currentPeriodCollected,
    int? totalHands,
    Value<int?> dueDayOfMonth = const Value.absent(),
    int? gracePeriodDays,
    String? lateFineAmount,
    String? whatsappSummary,
    String? memberContributionsJson,
    String? slotsJson,
  }) => CachedRule(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    amount: amount ?? this.amount,
    frequency: frequency ?? this.frequency,
    isMandatory: isMandatory ?? this.isMandatory,
    isMerryGoRound: isMerryGoRound ?? this.isMerryGoRound,
    isOptInLocked: isOptInLocked ?? this.isOptInLocked,
    isParticipating: isParticipating ?? this.isParticipating,
    myPeriodContributed: myPeriodContributed ?? this.myPeriodContributed,
    myTotalContributed: myTotalContributed ?? this.myTotalContributed,
    myStatus: myStatus ?? this.myStatus,
    participantCount: participantCount ?? this.participantCount,
    expectedPerRound: expectedPerRound ?? this.expectedPerRound,
    currentPeriodCollected:
        currentPeriodCollected ?? this.currentPeriodCollected,
    totalHands: totalHands ?? this.totalHands,
    dueDayOfMonth: dueDayOfMonth.present
        ? dueDayOfMonth.value
        : this.dueDayOfMonth,
    gracePeriodDays: gracePeriodDays ?? this.gracePeriodDays,
    lateFineAmount: lateFineAmount ?? this.lateFineAmount,
    whatsappSummary: whatsappSummary ?? this.whatsappSummary,
    memberContributionsJson:
        memberContributionsJson ?? this.memberContributionsJson,
    slotsJson: slotsJson ?? this.slotsJson,
  );
  CachedRule copyWithCompanion(CachedRulesCompanion data) {
    return CachedRule(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      amount: data.amount.present ? data.amount.value : this.amount,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      isMandatory: data.isMandatory.present
          ? data.isMandatory.value
          : this.isMandatory,
      isMerryGoRound: data.isMerryGoRound.present
          ? data.isMerryGoRound.value
          : this.isMerryGoRound,
      isOptInLocked: data.isOptInLocked.present
          ? data.isOptInLocked.value
          : this.isOptInLocked,
      isParticipating: data.isParticipating.present
          ? data.isParticipating.value
          : this.isParticipating,
      myPeriodContributed: data.myPeriodContributed.present
          ? data.myPeriodContributed.value
          : this.myPeriodContributed,
      myTotalContributed: data.myTotalContributed.present
          ? data.myTotalContributed.value
          : this.myTotalContributed,
      myStatus: data.myStatus.present ? data.myStatus.value : this.myStatus,
      participantCount: data.participantCount.present
          ? data.participantCount.value
          : this.participantCount,
      expectedPerRound: data.expectedPerRound.present
          ? data.expectedPerRound.value
          : this.expectedPerRound,
      currentPeriodCollected: data.currentPeriodCollected.present
          ? data.currentPeriodCollected.value
          : this.currentPeriodCollected,
      totalHands: data.totalHands.present
          ? data.totalHands.value
          : this.totalHands,
      dueDayOfMonth: data.dueDayOfMonth.present
          ? data.dueDayOfMonth.value
          : this.dueDayOfMonth,
      gracePeriodDays: data.gracePeriodDays.present
          ? data.gracePeriodDays.value
          : this.gracePeriodDays,
      lateFineAmount: data.lateFineAmount.present
          ? data.lateFineAmount.value
          : this.lateFineAmount,
      whatsappSummary: data.whatsappSummary.present
          ? data.whatsappSummary.value
          : this.whatsappSummary,
      memberContributionsJson: data.memberContributionsJson.present
          ? data.memberContributionsJson.value
          : this.memberContributionsJson,
      slotsJson: data.slotsJson.present ? data.slotsJson.value : this.slotsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRule(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('frequency: $frequency, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('isMerryGoRound: $isMerryGoRound, ')
          ..write('isOptInLocked: $isOptInLocked, ')
          ..write('isParticipating: $isParticipating, ')
          ..write('myPeriodContributed: $myPeriodContributed, ')
          ..write('myTotalContributed: $myTotalContributed, ')
          ..write('myStatus: $myStatus, ')
          ..write('participantCount: $participantCount, ')
          ..write('expectedPerRound: $expectedPerRound, ')
          ..write('currentPeriodCollected: $currentPeriodCollected, ')
          ..write('totalHands: $totalHands, ')
          ..write('dueDayOfMonth: $dueDayOfMonth, ')
          ..write('gracePeriodDays: $gracePeriodDays, ')
          ..write('lateFineAmount: $lateFineAmount, ')
          ..write('whatsappSummary: $whatsappSummary, ')
          ..write('memberContributionsJson: $memberContributionsJson, ')
          ..write('slotsJson: $slotsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    groupId,
    name,
    description,
    amount,
    frequency,
    isMandatory,
    isMerryGoRound,
    isOptInLocked,
    isParticipating,
    myPeriodContributed,
    myTotalContributed,
    myStatus,
    participantCount,
    expectedPerRound,
    currentPeriodCollected,
    totalHands,
    dueDayOfMonth,
    gracePeriodDays,
    lateFineAmount,
    whatsappSummary,
    memberContributionsJson,
    slotsJson,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRule &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.description == this.description &&
          other.amount == this.amount &&
          other.frequency == this.frequency &&
          other.isMandatory == this.isMandatory &&
          other.isMerryGoRound == this.isMerryGoRound &&
          other.isOptInLocked == this.isOptInLocked &&
          other.isParticipating == this.isParticipating &&
          other.myPeriodContributed == this.myPeriodContributed &&
          other.myTotalContributed == this.myTotalContributed &&
          other.myStatus == this.myStatus &&
          other.participantCount == this.participantCount &&
          other.expectedPerRound == this.expectedPerRound &&
          other.currentPeriodCollected == this.currentPeriodCollected &&
          other.totalHands == this.totalHands &&
          other.dueDayOfMonth == this.dueDayOfMonth &&
          other.gracePeriodDays == this.gracePeriodDays &&
          other.lateFineAmount == this.lateFineAmount &&
          other.whatsappSummary == this.whatsappSummary &&
          other.memberContributionsJson == this.memberContributionsJson &&
          other.slotsJson == this.slotsJson);
}

class CachedRulesCompanion extends UpdateCompanion<CachedRule> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> name;
  final Value<String?> description;
  final Value<String> amount;
  final Value<String> frequency;
  final Value<bool> isMandatory;
  final Value<bool> isMerryGoRound;
  final Value<bool> isOptInLocked;
  final Value<bool> isParticipating;
  final Value<String> myPeriodContributed;
  final Value<String> myTotalContributed;
  final Value<String> myStatus;
  final Value<int> participantCount;
  final Value<String> expectedPerRound;
  final Value<String> currentPeriodCollected;
  final Value<int> totalHands;
  final Value<int?> dueDayOfMonth;
  final Value<int> gracePeriodDays;
  final Value<String> lateFineAmount;
  final Value<String> whatsappSummary;
  final Value<String> memberContributionsJson;
  final Value<String> slotsJson;
  final Value<int> rowid;
  const CachedRulesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.amount = const Value.absent(),
    this.frequency = const Value.absent(),
    this.isMandatory = const Value.absent(),
    this.isMerryGoRound = const Value.absent(),
    this.isOptInLocked = const Value.absent(),
    this.isParticipating = const Value.absent(),
    this.myPeriodContributed = const Value.absent(),
    this.myTotalContributed = const Value.absent(),
    this.myStatus = const Value.absent(),
    this.participantCount = const Value.absent(),
    this.expectedPerRound = const Value.absent(),
    this.currentPeriodCollected = const Value.absent(),
    this.totalHands = const Value.absent(),
    this.dueDayOfMonth = const Value.absent(),
    this.gracePeriodDays = const Value.absent(),
    this.lateFineAmount = const Value.absent(),
    this.whatsappSummary = const Value.absent(),
    this.memberContributionsJson = const Value.absent(),
    this.slotsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedRulesCompanion.insert({
    required String id,
    required String groupId,
    required String name,
    this.description = const Value.absent(),
    required String amount,
    this.frequency = const Value.absent(),
    this.isMandatory = const Value.absent(),
    this.isMerryGoRound = const Value.absent(),
    this.isOptInLocked = const Value.absent(),
    this.isParticipating = const Value.absent(),
    this.myPeriodContributed = const Value.absent(),
    this.myTotalContributed = const Value.absent(),
    this.myStatus = const Value.absent(),
    this.participantCount = const Value.absent(),
    this.expectedPerRound = const Value.absent(),
    this.currentPeriodCollected = const Value.absent(),
    this.totalHands = const Value.absent(),
    this.dueDayOfMonth = const Value.absent(),
    this.gracePeriodDays = const Value.absent(),
    this.lateFineAmount = const Value.absent(),
    this.whatsappSummary = const Value.absent(),
    this.memberContributionsJson = const Value.absent(),
    this.slotsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       name = Value(name),
       amount = Value(amount);
  static Insertable<CachedRule> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? amount,
    Expression<String>? frequency,
    Expression<bool>? isMandatory,
    Expression<bool>? isMerryGoRound,
    Expression<bool>? isOptInLocked,
    Expression<bool>? isParticipating,
    Expression<String>? myPeriodContributed,
    Expression<String>? myTotalContributed,
    Expression<String>? myStatus,
    Expression<int>? participantCount,
    Expression<String>? expectedPerRound,
    Expression<String>? currentPeriodCollected,
    Expression<int>? totalHands,
    Expression<int>? dueDayOfMonth,
    Expression<int>? gracePeriodDays,
    Expression<String>? lateFineAmount,
    Expression<String>? whatsappSummary,
    Expression<String>? memberContributionsJson,
    Expression<String>? slotsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (amount != null) 'amount': amount,
      if (frequency != null) 'frequency': frequency,
      if (isMandatory != null) 'is_mandatory': isMandatory,
      if (isMerryGoRound != null) 'is_merry_go_round': isMerryGoRound,
      if (isOptInLocked != null) 'is_opt_in_locked': isOptInLocked,
      if (isParticipating != null) 'is_participating': isParticipating,
      if (myPeriodContributed != null)
        'my_period_contributed': myPeriodContributed,
      if (myTotalContributed != null)
        'my_total_contributed': myTotalContributed,
      if (myStatus != null) 'my_status': myStatus,
      if (participantCount != null) 'participant_count': participantCount,
      if (expectedPerRound != null) 'expected_per_round': expectedPerRound,
      if (currentPeriodCollected != null)
        'current_period_collected': currentPeriodCollected,
      if (totalHands != null) 'total_hands': totalHands,
      if (dueDayOfMonth != null) 'due_day_of_month': dueDayOfMonth,
      if (gracePeriodDays != null) 'grace_period_days': gracePeriodDays,
      if (lateFineAmount != null) 'late_fine_amount': lateFineAmount,
      if (whatsappSummary != null) 'whatsapp_summary': whatsappSummary,
      if (memberContributionsJson != null)
        'member_contributions_json': memberContributionsJson,
      if (slotsJson != null) 'slots_json': slotsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? name,
    Value<String?>? description,
    Value<String>? amount,
    Value<String>? frequency,
    Value<bool>? isMandatory,
    Value<bool>? isMerryGoRound,
    Value<bool>? isOptInLocked,
    Value<bool>? isParticipating,
    Value<String>? myPeriodContributed,
    Value<String>? myTotalContributed,
    Value<String>? myStatus,
    Value<int>? participantCount,
    Value<String>? expectedPerRound,
    Value<String>? currentPeriodCollected,
    Value<int>? totalHands,
    Value<int?>? dueDayOfMonth,
    Value<int>? gracePeriodDays,
    Value<String>? lateFineAmount,
    Value<String>? whatsappSummary,
    Value<String>? memberContributionsJson,
    Value<String>? slotsJson,
    Value<int>? rowid,
  }) {
    return CachedRulesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      frequency: frequency ?? this.frequency,
      isMandatory: isMandatory ?? this.isMandatory,
      isMerryGoRound: isMerryGoRound ?? this.isMerryGoRound,
      isOptInLocked: isOptInLocked ?? this.isOptInLocked,
      isParticipating: isParticipating ?? this.isParticipating,
      myPeriodContributed: myPeriodContributed ?? this.myPeriodContributed,
      myTotalContributed: myTotalContributed ?? this.myTotalContributed,
      myStatus: myStatus ?? this.myStatus,
      participantCount: participantCount ?? this.participantCount,
      expectedPerRound: expectedPerRound ?? this.expectedPerRound,
      currentPeriodCollected:
          currentPeriodCollected ?? this.currentPeriodCollected,
      totalHands: totalHands ?? this.totalHands,
      dueDayOfMonth: dueDayOfMonth ?? this.dueDayOfMonth,
      gracePeriodDays: gracePeriodDays ?? this.gracePeriodDays,
      lateFineAmount: lateFineAmount ?? this.lateFineAmount,
      whatsappSummary: whatsappSummary ?? this.whatsappSummary,
      memberContributionsJson:
          memberContributionsJson ?? this.memberContributionsJson,
      slotsJson: slotsJson ?? this.slotsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (isMandatory.present) {
      map['is_mandatory'] = Variable<bool>(isMandatory.value);
    }
    if (isMerryGoRound.present) {
      map['is_merry_go_round'] = Variable<bool>(isMerryGoRound.value);
    }
    if (isOptInLocked.present) {
      map['is_opt_in_locked'] = Variable<bool>(isOptInLocked.value);
    }
    if (isParticipating.present) {
      map['is_participating'] = Variable<bool>(isParticipating.value);
    }
    if (myPeriodContributed.present) {
      map['my_period_contributed'] = Variable<String>(
        myPeriodContributed.value,
      );
    }
    if (myTotalContributed.present) {
      map['my_total_contributed'] = Variable<String>(myTotalContributed.value);
    }
    if (myStatus.present) {
      map['my_status'] = Variable<String>(myStatus.value);
    }
    if (participantCount.present) {
      map['participant_count'] = Variable<int>(participantCount.value);
    }
    if (expectedPerRound.present) {
      map['expected_per_round'] = Variable<String>(expectedPerRound.value);
    }
    if (currentPeriodCollected.present) {
      map['current_period_collected'] = Variable<String>(
        currentPeriodCollected.value,
      );
    }
    if (totalHands.present) {
      map['total_hands'] = Variable<int>(totalHands.value);
    }
    if (dueDayOfMonth.present) {
      map['due_day_of_month'] = Variable<int>(dueDayOfMonth.value);
    }
    if (gracePeriodDays.present) {
      map['grace_period_days'] = Variable<int>(gracePeriodDays.value);
    }
    if (lateFineAmount.present) {
      map['late_fine_amount'] = Variable<String>(lateFineAmount.value);
    }
    if (whatsappSummary.present) {
      map['whatsapp_summary'] = Variable<String>(whatsappSummary.value);
    }
    if (memberContributionsJson.present) {
      map['member_contributions_json'] = Variable<String>(
        memberContributionsJson.value,
      );
    }
    if (slotsJson.present) {
      map['slots_json'] = Variable<String>(slotsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedRulesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('frequency: $frequency, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('isMerryGoRound: $isMerryGoRound, ')
          ..write('isOptInLocked: $isOptInLocked, ')
          ..write('isParticipating: $isParticipating, ')
          ..write('myPeriodContributed: $myPeriodContributed, ')
          ..write('myTotalContributed: $myTotalContributed, ')
          ..write('myStatus: $myStatus, ')
          ..write('participantCount: $participantCount, ')
          ..write('expectedPerRound: $expectedPerRound, ')
          ..write('currentPeriodCollected: $currentPeriodCollected, ')
          ..write('totalHands: $totalHands, ')
          ..write('dueDayOfMonth: $dueDayOfMonth, ')
          ..write('gracePeriodDays: $gracePeriodDays, ')
          ..write('lateFineAmount: $lateFineAmount, ')
          ..write('whatsappSummary: $whatsappSummary, ')
          ..write('memberContributionsJson: $memberContributionsJson, ')
          ..write('slotsJson: $slotsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMemberSummariesTable extends CachedMemberSummaries
    with TableInfo<$CachedMemberSummariesTable, CachedMemberSummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMemberSummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KES'),
  );
  static const VerificationMeta _savingsBalanceMeta = const VerificationMeta(
    'savingsBalance',
  );
  @override
  late final GeneratedColumn<String> savingsBalance = GeneratedColumn<String>(
    'savings_balance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _welfareBalanceMeta = const VerificationMeta(
    'welfareBalance',
  );
  @override
  late final GeneratedColumn<String> welfareBalance = GeneratedColumn<String>(
    'welfare_balance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _totalEquityMeta = const VerificationMeta(
    'totalEquity',
  );
  @override
  late final GeneratedColumn<String> totalEquity = GeneratedColumn<String>(
    'total_equity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _activeLoanPrincipalMeta =
      const VerificationMeta('activeLoanPrincipal');
  @override
  late final GeneratedColumn<String> activeLoanPrincipal =
      GeneratedColumn<String>(
        'active_loan_principal',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('0.00'),
      );
  static const VerificationMeta _unpaidFinesMeta = const VerificationMeta(
    'unpaidFines',
  );
  @override
  late final GeneratedColumn<String> unpaidFines = GeneratedColumn<String>(
    'unpaid_fines',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _monthlyContributionTargetMeta =
      const VerificationMeta('monthlyContributionTarget');
  @override
  late final GeneratedColumn<String> monthlyContributionTarget =
      GeneratedColumn<String>(
        'monthly_contribution_target',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('1000.00'),
      );
  static const VerificationMeta _currentMonthPaidMeta = const VerificationMeta(
    'currentMonthPaid',
  );
  @override
  late final GeneratedColumn<bool> currentMonthPaid = GeneratedColumn<bool>(
    'current_month_paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("current_month_paid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _contributionStreakMonthsMeta =
      const VerificationMeta('contributionStreakMonths');
  @override
  late final GeneratedColumn<int> contributionStreakMonths =
      GeneratedColumn<int>(
        'contribution_streak_months',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _nextDueDateMeta = const VerificationMeta(
    'nextDueDate',
  );
  @override
  late final GeneratedColumn<String> nextDueDate = GeneratedColumn<String>(
    'next_due_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sparklineJsonMeta = const VerificationMeta(
    'sparklineJson',
  );
  @override
  late final GeneratedColumn<String> sparklineJson = GeneratedColumn<String>(
    'sparkline_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _activeLoansJsonMeta = const VerificationMeta(
    'activeLoansJson',
  );
  @override
  late final GeneratedColumn<String> activeLoansJson = GeneratedColumn<String>(
    'active_loans_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    groupId,
    membershipId,
    currency,
    savingsBalance,
    welfareBalance,
    totalEquity,
    activeLoanPrincipal,
    unpaidFines,
    monthlyContributionTarget,
    currentMonthPaid,
    contributionStreakMonths,
    nextDueDate,
    sparklineJson,
    activeLoansJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_member_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMemberSummary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('savings_balance')) {
      context.handle(
        _savingsBalanceMeta,
        savingsBalance.isAcceptableOrUnknown(
          data['savings_balance']!,
          _savingsBalanceMeta,
        ),
      );
    }
    if (data.containsKey('welfare_balance')) {
      context.handle(
        _welfareBalanceMeta,
        welfareBalance.isAcceptableOrUnknown(
          data['welfare_balance']!,
          _welfareBalanceMeta,
        ),
      );
    }
    if (data.containsKey('total_equity')) {
      context.handle(
        _totalEquityMeta,
        totalEquity.isAcceptableOrUnknown(
          data['total_equity']!,
          _totalEquityMeta,
        ),
      );
    }
    if (data.containsKey('active_loan_principal')) {
      context.handle(
        _activeLoanPrincipalMeta,
        activeLoanPrincipal.isAcceptableOrUnknown(
          data['active_loan_principal']!,
          _activeLoanPrincipalMeta,
        ),
      );
    }
    if (data.containsKey('unpaid_fines')) {
      context.handle(
        _unpaidFinesMeta,
        unpaidFines.isAcceptableOrUnknown(
          data['unpaid_fines']!,
          _unpaidFinesMeta,
        ),
      );
    }
    if (data.containsKey('monthly_contribution_target')) {
      context.handle(
        _monthlyContributionTargetMeta,
        monthlyContributionTarget.isAcceptableOrUnknown(
          data['monthly_contribution_target']!,
          _monthlyContributionTargetMeta,
        ),
      );
    }
    if (data.containsKey('current_month_paid')) {
      context.handle(
        _currentMonthPaidMeta,
        currentMonthPaid.isAcceptableOrUnknown(
          data['current_month_paid']!,
          _currentMonthPaidMeta,
        ),
      );
    }
    if (data.containsKey('contribution_streak_months')) {
      context.handle(
        _contributionStreakMonthsMeta,
        contributionStreakMonths.isAcceptableOrUnknown(
          data['contribution_streak_months']!,
          _contributionStreakMonthsMeta,
        ),
      );
    }
    if (data.containsKey('next_due_date')) {
      context.handle(
        _nextDueDateMeta,
        nextDueDate.isAcceptableOrUnknown(
          data['next_due_date']!,
          _nextDueDateMeta,
        ),
      );
    }
    if (data.containsKey('sparkline_json')) {
      context.handle(
        _sparklineJsonMeta,
        sparklineJson.isAcceptableOrUnknown(
          data['sparkline_json']!,
          _sparklineJsonMeta,
        ),
      );
    }
    if (data.containsKey('active_loans_json')) {
      context.handle(
        _activeLoansJsonMeta,
        activeLoansJson.isAcceptableOrUnknown(
          data['active_loans_json']!,
          _activeLoansJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId};
  @override
  CachedMemberSummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMemberSummary(
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      savingsBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}savings_balance'],
      )!,
      welfareBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}welfare_balance'],
      )!,
      totalEquity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}total_equity'],
      )!,
      activeLoanPrincipal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_loan_principal'],
      )!,
      unpaidFines: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unpaid_fines'],
      )!,
      monthlyContributionTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}monthly_contribution_target'],
      )!,
      currentMonthPaid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}current_month_paid'],
      )!,
      contributionStreakMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contribution_streak_months'],
      )!,
      nextDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_due_date'],
      )!,
      sparklineJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sparkline_json'],
      )!,
      activeLoansJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_loans_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedMemberSummariesTable createAlias(String alias) {
    return $CachedMemberSummariesTable(attachedDatabase, alias);
  }
}

class CachedMemberSummary extends DataClass
    implements Insertable<CachedMemberSummary> {
  final String groupId;
  final String membershipId;
  final String currency;
  final String savingsBalance;
  final String welfareBalance;
  final String totalEquity;
  final String activeLoanPrincipal;
  final String unpaidFines;
  final String monthlyContributionTarget;
  final bool currentMonthPaid;
  final int contributionStreakMonths;
  final String nextDueDate;
  final String sparklineJson;
  final String activeLoansJson;
  final DateTime updatedAt;
  const CachedMemberSummary({
    required this.groupId,
    required this.membershipId,
    required this.currency,
    required this.savingsBalance,
    required this.welfareBalance,
    required this.totalEquity,
    required this.activeLoanPrincipal,
    required this.unpaidFines,
    required this.monthlyContributionTarget,
    required this.currentMonthPaid,
    required this.contributionStreakMonths,
    required this.nextDueDate,
    required this.sparklineJson,
    required this.activeLoansJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_id'] = Variable<String>(groupId);
    map['membership_id'] = Variable<String>(membershipId);
    map['currency'] = Variable<String>(currency);
    map['savings_balance'] = Variable<String>(savingsBalance);
    map['welfare_balance'] = Variable<String>(welfareBalance);
    map['total_equity'] = Variable<String>(totalEquity);
    map['active_loan_principal'] = Variable<String>(activeLoanPrincipal);
    map['unpaid_fines'] = Variable<String>(unpaidFines);
    map['monthly_contribution_target'] = Variable<String>(
      monthlyContributionTarget,
    );
    map['current_month_paid'] = Variable<bool>(currentMonthPaid);
    map['contribution_streak_months'] = Variable<int>(contributionStreakMonths);
    map['next_due_date'] = Variable<String>(nextDueDate);
    map['sparkline_json'] = Variable<String>(sparklineJson);
    map['active_loans_json'] = Variable<String>(activeLoansJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedMemberSummariesCompanion toCompanion(bool nullToAbsent) {
    return CachedMemberSummariesCompanion(
      groupId: Value(groupId),
      membershipId: Value(membershipId),
      currency: Value(currency),
      savingsBalance: Value(savingsBalance),
      welfareBalance: Value(welfareBalance),
      totalEquity: Value(totalEquity),
      activeLoanPrincipal: Value(activeLoanPrincipal),
      unpaidFines: Value(unpaidFines),
      monthlyContributionTarget: Value(monthlyContributionTarget),
      currentMonthPaid: Value(currentMonthPaid),
      contributionStreakMonths: Value(contributionStreakMonths),
      nextDueDate: Value(nextDueDate),
      sparklineJson: Value(sparklineJson),
      activeLoansJson: Value(activeLoansJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedMemberSummary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMemberSummary(
      groupId: serializer.fromJson<String>(json['groupId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      currency: serializer.fromJson<String>(json['currency']),
      savingsBalance: serializer.fromJson<String>(json['savingsBalance']),
      welfareBalance: serializer.fromJson<String>(json['welfareBalance']),
      totalEquity: serializer.fromJson<String>(json['totalEquity']),
      activeLoanPrincipal: serializer.fromJson<String>(
        json['activeLoanPrincipal'],
      ),
      unpaidFines: serializer.fromJson<String>(json['unpaidFines']),
      monthlyContributionTarget: serializer.fromJson<String>(
        json['monthlyContributionTarget'],
      ),
      currentMonthPaid: serializer.fromJson<bool>(json['currentMonthPaid']),
      contributionStreakMonths: serializer.fromJson<int>(
        json['contributionStreakMonths'],
      ),
      nextDueDate: serializer.fromJson<String>(json['nextDueDate']),
      sparklineJson: serializer.fromJson<String>(json['sparklineJson']),
      activeLoansJson: serializer.fromJson<String>(json['activeLoansJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupId': serializer.toJson<String>(groupId),
      'membershipId': serializer.toJson<String>(membershipId),
      'currency': serializer.toJson<String>(currency),
      'savingsBalance': serializer.toJson<String>(savingsBalance),
      'welfareBalance': serializer.toJson<String>(welfareBalance),
      'totalEquity': serializer.toJson<String>(totalEquity),
      'activeLoanPrincipal': serializer.toJson<String>(activeLoanPrincipal),
      'unpaidFines': serializer.toJson<String>(unpaidFines),
      'monthlyContributionTarget': serializer.toJson<String>(
        monthlyContributionTarget,
      ),
      'currentMonthPaid': serializer.toJson<bool>(currentMonthPaid),
      'contributionStreakMonths': serializer.toJson<int>(
        contributionStreakMonths,
      ),
      'nextDueDate': serializer.toJson<String>(nextDueDate),
      'sparklineJson': serializer.toJson<String>(sparklineJson),
      'activeLoansJson': serializer.toJson<String>(activeLoansJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedMemberSummary copyWith({
    String? groupId,
    String? membershipId,
    String? currency,
    String? savingsBalance,
    String? welfareBalance,
    String? totalEquity,
    String? activeLoanPrincipal,
    String? unpaidFines,
    String? monthlyContributionTarget,
    bool? currentMonthPaid,
    int? contributionStreakMonths,
    String? nextDueDate,
    String? sparklineJson,
    String? activeLoansJson,
    DateTime? updatedAt,
  }) => CachedMemberSummary(
    groupId: groupId ?? this.groupId,
    membershipId: membershipId ?? this.membershipId,
    currency: currency ?? this.currency,
    savingsBalance: savingsBalance ?? this.savingsBalance,
    welfareBalance: welfareBalance ?? this.welfareBalance,
    totalEquity: totalEquity ?? this.totalEquity,
    activeLoanPrincipal: activeLoanPrincipal ?? this.activeLoanPrincipal,
    unpaidFines: unpaidFines ?? this.unpaidFines,
    monthlyContributionTarget:
        monthlyContributionTarget ?? this.monthlyContributionTarget,
    currentMonthPaid: currentMonthPaid ?? this.currentMonthPaid,
    contributionStreakMonths:
        contributionStreakMonths ?? this.contributionStreakMonths,
    nextDueDate: nextDueDate ?? this.nextDueDate,
    sparklineJson: sparklineJson ?? this.sparklineJson,
    activeLoansJson: activeLoansJson ?? this.activeLoansJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedMemberSummary copyWithCompanion(CachedMemberSummariesCompanion data) {
    return CachedMemberSummary(
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      currency: data.currency.present ? data.currency.value : this.currency,
      savingsBalance: data.savingsBalance.present
          ? data.savingsBalance.value
          : this.savingsBalance,
      welfareBalance: data.welfareBalance.present
          ? data.welfareBalance.value
          : this.welfareBalance,
      totalEquity: data.totalEquity.present
          ? data.totalEquity.value
          : this.totalEquity,
      activeLoanPrincipal: data.activeLoanPrincipal.present
          ? data.activeLoanPrincipal.value
          : this.activeLoanPrincipal,
      unpaidFines: data.unpaidFines.present
          ? data.unpaidFines.value
          : this.unpaidFines,
      monthlyContributionTarget: data.monthlyContributionTarget.present
          ? data.monthlyContributionTarget.value
          : this.monthlyContributionTarget,
      currentMonthPaid: data.currentMonthPaid.present
          ? data.currentMonthPaid.value
          : this.currentMonthPaid,
      contributionStreakMonths: data.contributionStreakMonths.present
          ? data.contributionStreakMonths.value
          : this.contributionStreakMonths,
      nextDueDate: data.nextDueDate.present
          ? data.nextDueDate.value
          : this.nextDueDate,
      sparklineJson: data.sparklineJson.present
          ? data.sparklineJson.value
          : this.sparklineJson,
      activeLoansJson: data.activeLoansJson.present
          ? data.activeLoansJson.value
          : this.activeLoansJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMemberSummary(')
          ..write('groupId: $groupId, ')
          ..write('membershipId: $membershipId, ')
          ..write('currency: $currency, ')
          ..write('savingsBalance: $savingsBalance, ')
          ..write('welfareBalance: $welfareBalance, ')
          ..write('totalEquity: $totalEquity, ')
          ..write('activeLoanPrincipal: $activeLoanPrincipal, ')
          ..write('unpaidFines: $unpaidFines, ')
          ..write('monthlyContributionTarget: $monthlyContributionTarget, ')
          ..write('currentMonthPaid: $currentMonthPaid, ')
          ..write('contributionStreakMonths: $contributionStreakMonths, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('sparklineJson: $sparklineJson, ')
          ..write('activeLoansJson: $activeLoansJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    groupId,
    membershipId,
    currency,
    savingsBalance,
    welfareBalance,
    totalEquity,
    activeLoanPrincipal,
    unpaidFines,
    monthlyContributionTarget,
    currentMonthPaid,
    contributionStreakMonths,
    nextDueDate,
    sparklineJson,
    activeLoansJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMemberSummary &&
          other.groupId == this.groupId &&
          other.membershipId == this.membershipId &&
          other.currency == this.currency &&
          other.savingsBalance == this.savingsBalance &&
          other.welfareBalance == this.welfareBalance &&
          other.totalEquity == this.totalEquity &&
          other.activeLoanPrincipal == this.activeLoanPrincipal &&
          other.unpaidFines == this.unpaidFines &&
          other.monthlyContributionTarget == this.monthlyContributionTarget &&
          other.currentMonthPaid == this.currentMonthPaid &&
          other.contributionStreakMonths == this.contributionStreakMonths &&
          other.nextDueDate == this.nextDueDate &&
          other.sparklineJson == this.sparklineJson &&
          other.activeLoansJson == this.activeLoansJson &&
          other.updatedAt == this.updatedAt);
}

class CachedMemberSummariesCompanion
    extends UpdateCompanion<CachedMemberSummary> {
  final Value<String> groupId;
  final Value<String> membershipId;
  final Value<String> currency;
  final Value<String> savingsBalance;
  final Value<String> welfareBalance;
  final Value<String> totalEquity;
  final Value<String> activeLoanPrincipal;
  final Value<String> unpaidFines;
  final Value<String> monthlyContributionTarget;
  final Value<bool> currentMonthPaid;
  final Value<int> contributionStreakMonths;
  final Value<String> nextDueDate;
  final Value<String> sparklineJson;
  final Value<String> activeLoansJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedMemberSummariesCompanion({
    this.groupId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.currency = const Value.absent(),
    this.savingsBalance = const Value.absent(),
    this.welfareBalance = const Value.absent(),
    this.totalEquity = const Value.absent(),
    this.activeLoanPrincipal = const Value.absent(),
    this.unpaidFines = const Value.absent(),
    this.monthlyContributionTarget = const Value.absent(),
    this.currentMonthPaid = const Value.absent(),
    this.contributionStreakMonths = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.sparklineJson = const Value.absent(),
    this.activeLoansJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMemberSummariesCompanion.insert({
    required String groupId,
    required String membershipId,
    this.currency = const Value.absent(),
    this.savingsBalance = const Value.absent(),
    this.welfareBalance = const Value.absent(),
    this.totalEquity = const Value.absent(),
    this.activeLoanPrincipal = const Value.absent(),
    this.unpaidFines = const Value.absent(),
    this.monthlyContributionTarget = const Value.absent(),
    this.currentMonthPaid = const Value.absent(),
    this.contributionStreakMonths = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.sparklineJson = const Value.absent(),
    this.activeLoansJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       membershipId = Value(membershipId);
  static Insertable<CachedMemberSummary> custom({
    Expression<String>? groupId,
    Expression<String>? membershipId,
    Expression<String>? currency,
    Expression<String>? savingsBalance,
    Expression<String>? welfareBalance,
    Expression<String>? totalEquity,
    Expression<String>? activeLoanPrincipal,
    Expression<String>? unpaidFines,
    Expression<String>? monthlyContributionTarget,
    Expression<bool>? currentMonthPaid,
    Expression<int>? contributionStreakMonths,
    Expression<String>? nextDueDate,
    Expression<String>? sparklineJson,
    Expression<String>? activeLoansJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (membershipId != null) 'membership_id': membershipId,
      if (currency != null) 'currency': currency,
      if (savingsBalance != null) 'savings_balance': savingsBalance,
      if (welfareBalance != null) 'welfare_balance': welfareBalance,
      if (totalEquity != null) 'total_equity': totalEquity,
      if (activeLoanPrincipal != null)
        'active_loan_principal': activeLoanPrincipal,
      if (unpaidFines != null) 'unpaid_fines': unpaidFines,
      if (monthlyContributionTarget != null)
        'monthly_contribution_target': monthlyContributionTarget,
      if (currentMonthPaid != null) 'current_month_paid': currentMonthPaid,
      if (contributionStreakMonths != null)
        'contribution_streak_months': contributionStreakMonths,
      if (nextDueDate != null) 'next_due_date': nextDueDate,
      if (sparklineJson != null) 'sparkline_json': sparklineJson,
      if (activeLoansJson != null) 'active_loans_json': activeLoansJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMemberSummariesCompanion copyWith({
    Value<String>? groupId,
    Value<String>? membershipId,
    Value<String>? currency,
    Value<String>? savingsBalance,
    Value<String>? welfareBalance,
    Value<String>? totalEquity,
    Value<String>? activeLoanPrincipal,
    Value<String>? unpaidFines,
    Value<String>? monthlyContributionTarget,
    Value<bool>? currentMonthPaid,
    Value<int>? contributionStreakMonths,
    Value<String>? nextDueDate,
    Value<String>? sparklineJson,
    Value<String>? activeLoansJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedMemberSummariesCompanion(
      groupId: groupId ?? this.groupId,
      membershipId: membershipId ?? this.membershipId,
      currency: currency ?? this.currency,
      savingsBalance: savingsBalance ?? this.savingsBalance,
      welfareBalance: welfareBalance ?? this.welfareBalance,
      totalEquity: totalEquity ?? this.totalEquity,
      activeLoanPrincipal: activeLoanPrincipal ?? this.activeLoanPrincipal,
      unpaidFines: unpaidFines ?? this.unpaidFines,
      monthlyContributionTarget:
          monthlyContributionTarget ?? this.monthlyContributionTarget,
      currentMonthPaid: currentMonthPaid ?? this.currentMonthPaid,
      contributionStreakMonths:
          contributionStreakMonths ?? this.contributionStreakMonths,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      sparklineJson: sparklineJson ?? this.sparklineJson,
      activeLoansJson: activeLoansJson ?? this.activeLoansJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (savingsBalance.present) {
      map['savings_balance'] = Variable<String>(savingsBalance.value);
    }
    if (welfareBalance.present) {
      map['welfare_balance'] = Variable<String>(welfareBalance.value);
    }
    if (totalEquity.present) {
      map['total_equity'] = Variable<String>(totalEquity.value);
    }
    if (activeLoanPrincipal.present) {
      map['active_loan_principal'] = Variable<String>(
        activeLoanPrincipal.value,
      );
    }
    if (unpaidFines.present) {
      map['unpaid_fines'] = Variable<String>(unpaidFines.value);
    }
    if (monthlyContributionTarget.present) {
      map['monthly_contribution_target'] = Variable<String>(
        monthlyContributionTarget.value,
      );
    }
    if (currentMonthPaid.present) {
      map['current_month_paid'] = Variable<bool>(currentMonthPaid.value);
    }
    if (contributionStreakMonths.present) {
      map['contribution_streak_months'] = Variable<int>(
        contributionStreakMonths.value,
      );
    }
    if (nextDueDate.present) {
      map['next_due_date'] = Variable<String>(nextDueDate.value);
    }
    if (sparklineJson.present) {
      map['sparkline_json'] = Variable<String>(sparklineJson.value);
    }
    if (activeLoansJson.present) {
      map['active_loans_json'] = Variable<String>(activeLoansJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMemberSummariesCompanion(')
          ..write('groupId: $groupId, ')
          ..write('membershipId: $membershipId, ')
          ..write('currency: $currency, ')
          ..write('savingsBalance: $savingsBalance, ')
          ..write('welfareBalance: $welfareBalance, ')
          ..write('totalEquity: $totalEquity, ')
          ..write('activeLoanPrincipal: $activeLoanPrincipal, ')
          ..write('unpaidFines: $unpaidFines, ')
          ..write('monthlyContributionTarget: $monthlyContributionTarget, ')
          ..write('currentMonthPaid: $currentMonthPaid, ')
          ..write('contributionStreakMonths: $contributionStreakMonths, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('sparklineJson: $sparklineJson, ')
          ..write('activeLoansJson: $activeLoansJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMembersTable extends CachedMembers
    with TableInfo<$CachedMembersTable, CachedMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savingsMeta = const VerificationMeta(
    'savings',
  );
  @override
  late final GeneratedColumn<String> savings = GeneratedColumn<String>(
    'savings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  static const VerificationMeta _loanPrincipalMeta = const VerificationMeta(
    'loanPrincipal',
  );
  @override
  late final GeneratedColumn<String> loanPrincipal = GeneratedColumn<String>(
    'loan_principal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0.00'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    fullName,
    phone,
    role,
    savings,
    loanPrincipal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('savings')) {
      context.handle(
        _savingsMeta,
        savings.isAcceptableOrUnknown(data['savings']!, _savingsMeta),
      );
    }
    if (data.containsKey('loan_principal')) {
      context.handle(
        _loanPrincipalMeta,
        loanPrincipal.isAcceptableOrUnknown(
          data['loan_principal']!,
          _loanPrincipalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMember(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      savings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}savings'],
      )!,
      loanPrincipal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loan_principal'],
      )!,
    );
  }

  @override
  $CachedMembersTable createAlias(String alias) {
    return $CachedMembersTable(attachedDatabase, alias);
  }
}

class CachedMember extends DataClass implements Insertable<CachedMember> {
  final String id;
  final String groupId;
  final String fullName;
  final String phone;
  final String role;
  final String savings;
  final String loanPrincipal;
  const CachedMember({
    required this.id,
    required this.groupId,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.savings,
    required this.loanPrincipal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['full_name'] = Variable<String>(fullName);
    map['phone'] = Variable<String>(phone);
    map['role'] = Variable<String>(role);
    map['savings'] = Variable<String>(savings);
    map['loan_principal'] = Variable<String>(loanPrincipal);
    return map;
  }

  CachedMembersCompanion toCompanion(bool nullToAbsent) {
    return CachedMembersCompanion(
      id: Value(id),
      groupId: Value(groupId),
      fullName: Value(fullName),
      phone: Value(phone),
      role: Value(role),
      savings: Value(savings),
      loanPrincipal: Value(loanPrincipal),
    );
  }

  factory CachedMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMember(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone: serializer.fromJson<String>(json['phone']),
      role: serializer.fromJson<String>(json['role']),
      savings: serializer.fromJson<String>(json['savings']),
      loanPrincipal: serializer.fromJson<String>(json['loanPrincipal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'fullName': serializer.toJson<String>(fullName),
      'phone': serializer.toJson<String>(phone),
      'role': serializer.toJson<String>(role),
      'savings': serializer.toJson<String>(savings),
      'loanPrincipal': serializer.toJson<String>(loanPrincipal),
    };
  }

  CachedMember copyWith({
    String? id,
    String? groupId,
    String? fullName,
    String? phone,
    String? role,
    String? savings,
    String? loanPrincipal,
  }) => CachedMember(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    role: role ?? this.role,
    savings: savings ?? this.savings,
    loanPrincipal: loanPrincipal ?? this.loanPrincipal,
  );
  CachedMember copyWithCompanion(CachedMembersCompanion data) {
    return CachedMember(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone: data.phone.present ? data.phone.value : this.phone,
      role: data.role.present ? data.role.value : this.role,
      savings: data.savings.present ? data.savings.value : this.savings,
      loanPrincipal: data.loanPrincipal.present
          ? data.loanPrincipal.value
          : this.loanPrincipal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMember(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('role: $role, ')
          ..write('savings: $savings, ')
          ..write('loanPrincipal: $loanPrincipal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, groupId, fullName, phone, role, savings, loanPrincipal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMember &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.fullName == this.fullName &&
          other.phone == this.phone &&
          other.role == this.role &&
          other.savings == this.savings &&
          other.loanPrincipal == this.loanPrincipal);
}

class CachedMembersCompanion extends UpdateCompanion<CachedMember> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> fullName;
  final Value<String> phone;
  final Value<String> role;
  final Value<String> savings;
  final Value<String> loanPrincipal;
  final Value<int> rowid;
  const CachedMembersCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone = const Value.absent(),
    this.role = const Value.absent(),
    this.savings = const Value.absent(),
    this.loanPrincipal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMembersCompanion.insert({
    required String id,
    required String groupId,
    required String fullName,
    required String phone,
    required String role,
    this.savings = const Value.absent(),
    this.loanPrincipal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       fullName = Value(fullName),
       phone = Value(phone),
       role = Value(role);
  static Insertable<CachedMember> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? fullName,
    Expression<String>? phone,
    Expression<String>? role,
    Expression<String>? savings,
    Expression<String>? loanPrincipal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (role != null) 'role': role,
      if (savings != null) 'savings': savings,
      if (loanPrincipal != null) 'loan_principal': loanPrincipal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMembersCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? fullName,
    Value<String>? phone,
    Value<String>? role,
    Value<String>? savings,
    Value<String>? loanPrincipal,
    Value<int>? rowid,
  }) {
    return CachedMembersCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      savings: savings ?? this.savings,
      loanPrincipal: loanPrincipal ?? this.loanPrincipal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (savings.present) {
      map['savings'] = Variable<String>(savings.value);
    }
    if (loanPrincipal.present) {
      map['loan_principal'] = Variable<String>(loanPrincipal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMembersCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('role: $role, ')
          ..write('savings: $savings, ')
          ..write('loanPrincipal: $loanPrincipal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedContributionsTable extends CachedContributions
    with TableInfo<$CachedContributionsTable, CachedContribution> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedContributionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberNameMeta = const VerificationMeta(
    'memberName',
  );
  @override
  late final GeneratedColumn<String> memberName = GeneratedColumn<String>(
    'member_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodMonthMeta = const VerificationMeta(
    'periodMonth',
  );
  @override
  late final GeneratedColumn<String> periodMonth = GeneratedColumn<String>(
    'period_month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalRefMeta = const VerificationMeta(
    'externalRef',
  );
  @override
  late final GeneratedColumn<String> externalRef = GeneratedColumn<String>(
    'external_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    memberName,
    category,
    amount,
    periodMonth,
    paymentMethod,
    externalRef,
    paidAt,
    syncStatus,
    idempotencyKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_contributions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedContribution> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('member_name')) {
      context.handle(
        _memberNameMeta,
        memberName.isAcceptableOrUnknown(data['member_name']!, _memberNameMeta),
      );
    } else if (isInserting) {
      context.missing(_memberNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('period_month')) {
      context.handle(
        _periodMonthMeta,
        periodMonth.isAcceptableOrUnknown(
          data['period_month']!,
          _periodMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodMonthMeta);
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentMethodMeta);
    }
    if (data.containsKey('external_ref')) {
      context.handle(
        _externalRefMeta,
        externalRef.isAcceptableOrUnknown(
          data['external_ref']!,
          _externalRefMeta,
        ),
      );
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedContribution map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedContribution(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      memberName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      )!,
      periodMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_month'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      externalRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_ref'],
      ),
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
    );
  }

  @override
  $CachedContributionsTable createAlias(String alias) {
    return $CachedContributionsTable(attachedDatabase, alias);
  }
}

class CachedContribution extends DataClass
    implements Insertable<CachedContribution> {
  final String id;
  final String groupId;
  final String memberName;
  final String category;
  final String amount;
  final String periodMonth;
  final String paymentMethod;
  final String? externalRef;
  final DateTime paidAt;
  final String syncStatus;
  final String idempotencyKey;
  const CachedContribution({
    required this.id,
    required this.groupId,
    required this.memberName,
    required this.category,
    required this.amount,
    required this.periodMonth,
    required this.paymentMethod,
    this.externalRef,
    required this.paidAt,
    required this.syncStatus,
    required this.idempotencyKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['member_name'] = Variable<String>(memberName);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<String>(amount);
    map['period_month'] = Variable<String>(periodMonth);
    map['payment_method'] = Variable<String>(paymentMethod);
    if (!nullToAbsent || externalRef != null) {
      map['external_ref'] = Variable<String>(externalRef);
    }
    map['paid_at'] = Variable<DateTime>(paidAt);
    map['sync_status'] = Variable<String>(syncStatus);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    return map;
  }

  CachedContributionsCompanion toCompanion(bool nullToAbsent) {
    return CachedContributionsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      memberName: Value(memberName),
      category: Value(category),
      amount: Value(amount),
      periodMonth: Value(periodMonth),
      paymentMethod: Value(paymentMethod),
      externalRef: externalRef == null && nullToAbsent
          ? const Value.absent()
          : Value(externalRef),
      paidAt: Value(paidAt),
      syncStatus: Value(syncStatus),
      idempotencyKey: Value(idempotencyKey),
    );
  }

  factory CachedContribution.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedContribution(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      memberName: serializer.fromJson<String>(json['memberName']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<String>(json['amount']),
      periodMonth: serializer.fromJson<String>(json['periodMonth']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      externalRef: serializer.fromJson<String?>(json['externalRef']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'memberName': serializer.toJson<String>(memberName),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<String>(amount),
      'periodMonth': serializer.toJson<String>(periodMonth),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'externalRef': serializer.toJson<String?>(externalRef),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
    };
  }

  CachedContribution copyWith({
    String? id,
    String? groupId,
    String? memberName,
    String? category,
    String? amount,
    String? periodMonth,
    String? paymentMethod,
    Value<String?> externalRef = const Value.absent(),
    DateTime? paidAt,
    String? syncStatus,
    String? idempotencyKey,
  }) => CachedContribution(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    memberName: memberName ?? this.memberName,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    periodMonth: periodMonth ?? this.periodMonth,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    externalRef: externalRef.present ? externalRef.value : this.externalRef,
    paidAt: paidAt ?? this.paidAt,
    syncStatus: syncStatus ?? this.syncStatus,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
  );
  CachedContribution copyWithCompanion(CachedContributionsCompanion data) {
    return CachedContribution(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      memberName: data.memberName.present
          ? data.memberName.value
          : this.memberName,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      periodMonth: data.periodMonth.present
          ? data.periodMonth.value
          : this.periodMonth,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      externalRef: data.externalRef.present
          ? data.externalRef.value
          : this.externalRef,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedContribution(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberName: $memberName, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('periodMonth: $periodMonth, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('externalRef: $externalRef, ')
          ..write('paidAt: $paidAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('idempotencyKey: $idempotencyKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    memberName,
    category,
    amount,
    periodMonth,
    paymentMethod,
    externalRef,
    paidAt,
    syncStatus,
    idempotencyKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedContribution &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.memberName == this.memberName &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.periodMonth == this.periodMonth &&
          other.paymentMethod == this.paymentMethod &&
          other.externalRef == this.externalRef &&
          other.paidAt == this.paidAt &&
          other.syncStatus == this.syncStatus &&
          other.idempotencyKey == this.idempotencyKey);
}

class CachedContributionsCompanion extends UpdateCompanion<CachedContribution> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> memberName;
  final Value<String> category;
  final Value<String> amount;
  final Value<String> periodMonth;
  final Value<String> paymentMethod;
  final Value<String?> externalRef;
  final Value<DateTime> paidAt;
  final Value<String> syncStatus;
  final Value<String> idempotencyKey;
  final Value<int> rowid;
  const CachedContributionsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.memberName = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.periodMonth = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.externalRef = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedContributionsCompanion.insert({
    required String id,
    required String groupId,
    required String memberName,
    required String category,
    required String amount,
    required String periodMonth,
    required String paymentMethod,
    this.externalRef = const Value.absent(),
    required DateTime paidAt,
    this.syncStatus = const Value.absent(),
    required String idempotencyKey,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       memberName = Value(memberName),
       category = Value(category),
       amount = Value(amount),
       periodMonth = Value(periodMonth),
       paymentMethod = Value(paymentMethod),
       paidAt = Value(paidAt),
       idempotencyKey = Value(idempotencyKey);
  static Insertable<CachedContribution> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? memberName,
    Expression<String>? category,
    Expression<String>? amount,
    Expression<String>? periodMonth,
    Expression<String>? paymentMethod,
    Expression<String>? externalRef,
    Expression<DateTime>? paidAt,
    Expression<String>? syncStatus,
    Expression<String>? idempotencyKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (memberName != null) 'member_name': memberName,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (periodMonth != null) 'period_month': periodMonth,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (externalRef != null) 'external_ref': externalRef,
      if (paidAt != null) 'paid_at': paidAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedContributionsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? memberName,
    Value<String>? category,
    Value<String>? amount,
    Value<String>? periodMonth,
    Value<String>? paymentMethod,
    Value<String?>? externalRef,
    Value<DateTime>? paidAt,
    Value<String>? syncStatus,
    Value<String>? idempotencyKey,
    Value<int>? rowid,
  }) {
    return CachedContributionsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      memberName: memberName ?? this.memberName,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      periodMonth: periodMonth ?? this.periodMonth,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      externalRef: externalRef ?? this.externalRef,
      paidAt: paidAt ?? this.paidAt,
      syncStatus: syncStatus ?? this.syncStatus,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (memberName.present) {
      map['member_name'] = Variable<String>(memberName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (periodMonth.present) {
      map['period_month'] = Variable<String>(periodMonth.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (externalRef.present) {
      map['external_ref'] = Variable<String>(externalRef.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedContributionsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberName: $memberName, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('periodMonth: $periodMonth, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('externalRef: $externalRef, ')
          ..write('paidAt: $paidAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMeetingsTable extends CachedMeetings
    with TableInfo<$CachedMeetingsTable, CachedMeeting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMeetingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<String> minutes = GeneratedColumn<String>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attendancesJsonMeta = const VerificationMeta(
    'attendancesJson',
  );
  @override
  late final GeneratedColumn<String> attendancesJson = GeneratedColumn<String>(
    'attendances_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    title,
    scheduledAt,
    location,
    minutes,
    attendancesJson,
    syncStatus,
    idempotencyKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_meetings';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMeeting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('attendances_json')) {
      context.handle(
        _attendancesJsonMeta,
        attendancesJson.isAcceptableOrUnknown(
          data['attendances_json']!,
          _attendancesJsonMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedMeeting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMeeting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}minutes'],
      ),
      attendancesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attendances_json'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
    );
  }

  @override
  $CachedMeetingsTable createAlias(String alias) {
    return $CachedMeetingsTable(attachedDatabase, alias);
  }
}

class CachedMeeting extends DataClass implements Insertable<CachedMeeting> {
  final String id;
  final String groupId;
  final String title;
  final DateTime scheduledAt;
  final String? location;
  final String? minutes;
  final String attendancesJson;
  final String syncStatus;
  final String idempotencyKey;
  const CachedMeeting({
    required this.id,
    required this.groupId,
    required this.title,
    required this.scheduledAt,
    this.location,
    this.minutes,
    required this.attendancesJson,
    required this.syncStatus,
    required this.idempotencyKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['title'] = Variable<String>(title);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<String>(minutes);
    }
    map['attendances_json'] = Variable<String>(attendancesJson);
    map['sync_status'] = Variable<String>(syncStatus);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    return map;
  }

  CachedMeetingsCompanion toCompanion(bool nullToAbsent) {
    return CachedMeetingsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      title: Value(title),
      scheduledAt: Value(scheduledAt),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
      attendancesJson: Value(attendancesJson),
      syncStatus: Value(syncStatus),
      idempotencyKey: Value(idempotencyKey),
    );
  }

  factory CachedMeeting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMeeting(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      title: serializer.fromJson<String>(json['title']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      location: serializer.fromJson<String?>(json['location']),
      minutes: serializer.fromJson<String?>(json['minutes']),
      attendancesJson: serializer.fromJson<String>(json['attendancesJson']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'title': serializer.toJson<String>(title),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'location': serializer.toJson<String?>(location),
      'minutes': serializer.toJson<String?>(minutes),
      'attendancesJson': serializer.toJson<String>(attendancesJson),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
    };
  }

  CachedMeeting copyWith({
    String? id,
    String? groupId,
    String? title,
    DateTime? scheduledAt,
    Value<String?> location = const Value.absent(),
    Value<String?> minutes = const Value.absent(),
    String? attendancesJson,
    String? syncStatus,
    String? idempotencyKey,
  }) => CachedMeeting(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    title: title ?? this.title,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    location: location.present ? location.value : this.location,
    minutes: minutes.present ? minutes.value : this.minutes,
    attendancesJson: attendancesJson ?? this.attendancesJson,
    syncStatus: syncStatus ?? this.syncStatus,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
  );
  CachedMeeting copyWithCompanion(CachedMeetingsCompanion data) {
    return CachedMeeting(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      title: data.title.present ? data.title.value : this.title,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      location: data.location.present ? data.location.value : this.location,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      attendancesJson: data.attendancesJson.present
          ? data.attendancesJson.value
          : this.attendancesJson,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMeeting(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('location: $location, ')
          ..write('minutes: $minutes, ')
          ..write('attendancesJson: $attendancesJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('idempotencyKey: $idempotencyKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    title,
    scheduledAt,
    location,
    minutes,
    attendancesJson,
    syncStatus,
    idempotencyKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMeeting &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.title == this.title &&
          other.scheduledAt == this.scheduledAt &&
          other.location == this.location &&
          other.minutes == this.minutes &&
          other.attendancesJson == this.attendancesJson &&
          other.syncStatus == this.syncStatus &&
          other.idempotencyKey == this.idempotencyKey);
}

class CachedMeetingsCompanion extends UpdateCompanion<CachedMeeting> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> title;
  final Value<DateTime> scheduledAt;
  final Value<String?> location;
  final Value<String?> minutes;
  final Value<String> attendancesJson;
  final Value<String> syncStatus;
  final Value<String> idempotencyKey;
  final Value<int> rowid;
  const CachedMeetingsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.title = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.location = const Value.absent(),
    this.minutes = const Value.absent(),
    this.attendancesJson = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMeetingsCompanion.insert({
    required String id,
    required String groupId,
    required String title,
    required DateTime scheduledAt,
    this.location = const Value.absent(),
    this.minutes = const Value.absent(),
    this.attendancesJson = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required String idempotencyKey,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       title = Value(title),
       scheduledAt = Value(scheduledAt),
       idempotencyKey = Value(idempotencyKey);
  static Insertable<CachedMeeting> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? title,
    Expression<DateTime>? scheduledAt,
    Expression<String>? location,
    Expression<String>? minutes,
    Expression<String>? attendancesJson,
    Expression<String>? syncStatus,
    Expression<String>? idempotencyKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (title != null) 'title': title,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (location != null) 'location': location,
      if (minutes != null) 'minutes': minutes,
      if (attendancesJson != null) 'attendances_json': attendancesJson,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMeetingsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? title,
    Value<DateTime>? scheduledAt,
    Value<String?>? location,
    Value<String?>? minutes,
    Value<String>? attendancesJson,
    Value<String>? syncStatus,
    Value<String>? idempotencyKey,
    Value<int>? rowid,
  }) {
    return CachedMeetingsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      location: location ?? this.location,
      minutes: minutes ?? this.minutes,
      attendancesJson: attendancesJson ?? this.attendancesJson,
      syncStatus: syncStatus ?? this.syncStatus,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<String>(minutes.value);
    }
    if (attendancesJson.present) {
      map['attendances_json'] = Variable<String>(attendancesJson.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMeetingsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('location: $location, ')
          ..write('minutes: $minutes, ')
          ..write('attendancesJson: $attendancesJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingSyncOpsTable extends PendingSyncOps
    with TableInfo<$PendingSyncOpsTable, PendingSyncOp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSyncOpsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localEntityIdMeta = const VerificationMeta(
    'localEntityId',
  );
  @override
  late final GeneratedColumn<String> localEntityId = GeneratedColumn<String>(
    'local_entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endpointMeta = const VerificationMeta(
    'endpoint',
  );
  @override
  late final GeneratedColumn<String> endpoint = GeneratedColumn<String>(
    'endpoint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _httpMethodMeta = const VerificationMeta(
    'httpMethod',
  );
  @override
  late final GeneratedColumn<String> httpMethod = GeneratedColumn<String>(
    'http_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    groupId,
    entityType,
    localEntityId,
    endpoint,
    httpMethod,
    payloadJson,
    status,
    retryCount,
    lastError,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_sync_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingSyncOp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('local_entity_id')) {
      context.handle(
        _localEntityIdMeta,
        localEntityId.isAcceptableOrUnknown(
          data['local_entity_id']!,
          _localEntityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localEntityIdMeta);
    }
    if (data.containsKey('endpoint')) {
      context.handle(
        _endpointMeta,
        endpoint.isAcceptableOrUnknown(data['endpoint']!, _endpointMeta),
      );
    } else if (isInserting) {
      context.missing(_endpointMeta);
    }
    if (data.containsKey('http_method')) {
      context.handle(
        _httpMethodMeta,
        httpMethod.isAcceptableOrUnknown(data['http_method']!, _httpMethodMeta),
      );
    } else if (isInserting) {
      context.missing(_httpMethodMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingSyncOp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingSyncOp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      localEntityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_entity_id'],
      )!,
      endpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endpoint'],
      )!,
      httpMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}http_method'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PendingSyncOpsTable createAlias(String alias) {
    return $PendingSyncOpsTable(attachedDatabase, alias);
  }
}

class PendingSyncOp extends DataClass implements Insertable<PendingSyncOp> {
  final int id;
  final String idempotencyKey;
  final String groupId;
  final String entityType;
  final String localEntityId;
  final String endpoint;
  final String httpMethod;
  final String payloadJson;
  final String status;
  final int retryCount;
  final String? lastError;
  final DateTime createdAt;
  const PendingSyncOp({
    required this.id,
    required this.idempotencyKey,
    required this.groupId,
    required this.entityType,
    required this.localEntityId,
    required this.endpoint,
    required this.httpMethod,
    required this.payloadJson,
    required this.status,
    required this.retryCount,
    this.lastError,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['group_id'] = Variable<String>(groupId);
    map['entity_type'] = Variable<String>(entityType);
    map['local_entity_id'] = Variable<String>(localEntityId);
    map['endpoint'] = Variable<String>(endpoint);
    map['http_method'] = Variable<String>(httpMethod);
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingSyncOpsCompanion toCompanion(bool nullToAbsent) {
    return PendingSyncOpsCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      groupId: Value(groupId),
      entityType: Value(entityType),
      localEntityId: Value(localEntityId),
      endpoint: Value(endpoint),
      httpMethod: Value(httpMethod),
      payloadJson: Value(payloadJson),
      status: Value(status),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory PendingSyncOp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingSyncOp(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      groupId: serializer.fromJson<String>(json['groupId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      localEntityId: serializer.fromJson<String>(json['localEntityId']),
      endpoint: serializer.fromJson<String>(json['endpoint']),
      httpMethod: serializer.fromJson<String>(json['httpMethod']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'groupId': serializer.toJson<String>(groupId),
      'entityType': serializer.toJson<String>(entityType),
      'localEntityId': serializer.toJson<String>(localEntityId),
      'endpoint': serializer.toJson<String>(endpoint),
      'httpMethod': serializer.toJson<String>(httpMethod),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingSyncOp copyWith({
    int? id,
    String? idempotencyKey,
    String? groupId,
    String? entityType,
    String? localEntityId,
    String? endpoint,
    String? httpMethod,
    String? payloadJson,
    String? status,
    int? retryCount,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
  }) => PendingSyncOp(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    groupId: groupId ?? this.groupId,
    entityType: entityType ?? this.entityType,
    localEntityId: localEntityId ?? this.localEntityId,
    endpoint: endpoint ?? this.endpoint,
    httpMethod: httpMethod ?? this.httpMethod,
    payloadJson: payloadJson ?? this.payloadJson,
    status: status ?? this.status,
    retryCount: retryCount ?? this.retryCount,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
  );
  PendingSyncOp copyWithCompanion(PendingSyncOpsCompanion data) {
    return PendingSyncOp(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      localEntityId: data.localEntityId.present
          ? data.localEntityId.value
          : this.localEntityId,
      endpoint: data.endpoint.present ? data.endpoint.value : this.endpoint,
      httpMethod: data.httpMethod.present
          ? data.httpMethod.value
          : this.httpMethod,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncOp(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('groupId: $groupId, ')
          ..write('entityType: $entityType, ')
          ..write('localEntityId: $localEntityId, ')
          ..write('endpoint: $endpoint, ')
          ..write('httpMethod: $httpMethod, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idempotencyKey,
    groupId,
    entityType,
    localEntityId,
    endpoint,
    httpMethod,
    payloadJson,
    status,
    retryCount,
    lastError,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingSyncOp &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.groupId == this.groupId &&
          other.entityType == this.entityType &&
          other.localEntityId == this.localEntityId &&
          other.endpoint == this.endpoint &&
          other.httpMethod == this.httpMethod &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class PendingSyncOpsCompanion extends UpdateCompanion<PendingSyncOp> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> groupId;
  final Value<String> entityType;
  final Value<String> localEntityId;
  final Value<String> endpoint;
  final Value<String> httpMethod;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  const PendingSyncOpsCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.groupId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.localEntityId = const Value.absent(),
    this.endpoint = const Value.absent(),
    this.httpMethod = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PendingSyncOpsCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String groupId,
    required String entityType,
    required String localEntityId,
    required String endpoint,
    required String httpMethod,
    required String payloadJson,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       groupId = Value(groupId),
       entityType = Value(entityType),
       localEntityId = Value(localEntityId),
       endpoint = Value(endpoint),
       httpMethod = Value(httpMethod),
       payloadJson = Value(payloadJson);
  static Insertable<PendingSyncOp> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? groupId,
    Expression<String>? entityType,
    Expression<String>? localEntityId,
    Expression<String>? endpoint,
    Expression<String>? httpMethod,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (groupId != null) 'group_id': groupId,
      if (entityType != null) 'entity_type': entityType,
      if (localEntityId != null) 'local_entity_id': localEntityId,
      if (endpoint != null) 'endpoint': endpoint,
      if (httpMethod != null) 'http_method': httpMethod,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PendingSyncOpsCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? groupId,
    Value<String>? entityType,
    Value<String>? localEntityId,
    Value<String>? endpoint,
    Value<String>? httpMethod,
    Value<String>? payloadJson,
    Value<String>? status,
    Value<int>? retryCount,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
  }) {
    return PendingSyncOpsCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      groupId: groupId ?? this.groupId,
      entityType: entityType ?? this.entityType,
      localEntityId: localEntityId ?? this.localEntityId,
      endpoint: endpoint ?? this.endpoint,
      httpMethod: httpMethod ?? this.httpMethod,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (localEntityId.present) {
      map['local_entity_id'] = Variable<String>(localEntityId.value);
    }
    if (endpoint.present) {
      map['endpoint'] = Variable<String>(endpoint.value);
    }
    if (httpMethod.present) {
      map['http_method'] = Variable<String>(httpMethod.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncOpsCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('groupId: $groupId, ')
          ..write('entityType: $entityType, ')
          ..write('localEntityId: $localEntityId, ')
          ..write('endpoint: $endpoint, ')
          ..write('httpMethod: $httpMethod, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedGroupsTable cachedGroups = $CachedGroupsTable(this);
  late final $CachedRulesTable cachedRules = $CachedRulesTable(this);
  late final $CachedMemberSummariesTable cachedMemberSummaries =
      $CachedMemberSummariesTable(this);
  late final $CachedMembersTable cachedMembers = $CachedMembersTable(this);
  late final $CachedContributionsTable cachedContributions =
      $CachedContributionsTable(this);
  late final $CachedMeetingsTable cachedMeetings = $CachedMeetingsTable(this);
  late final $PendingSyncOpsTable pendingSyncOps = $PendingSyncOpsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedGroups,
    cachedRules,
    cachedMemberSummaries,
    cachedMembers,
    cachedContributions,
    cachedMeetings,
    pendingSyncOps,
  ];
}

typedef $$CachedGroupsTableCreateCompanionBuilder =
    CachedGroupsCompanion Function({
      required String id,
      required String name,
      Value<String> currency,
      Value<bool> enableLoans,
      required String inviteCode,
      required String myRole,
      required String myMembershipId,
      Value<int> memberCount,
      Value<String> poolBalance,
      Value<String> totalSavings,
      Value<String> activeLoansPrincipal,
      Value<String> contributionAmount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CachedGroupsTableUpdateCompanionBuilder =
    CachedGroupsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> currency,
      Value<bool> enableLoans,
      Value<String> inviteCode,
      Value<String> myRole,
      Value<String> myMembershipId,
      Value<int> memberCount,
      Value<String> poolBalance,
      Value<String> totalSavings,
      Value<String> activeLoansPrincipal,
      Value<String> contributionAmount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedGroupsTable> {
  $$CachedGroupsTableFilterComposer({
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

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableLoans => $composableBuilder(
    column: $table.enableLoans,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myRole => $composableBuilder(
    column: $table.myRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myMembershipId => $composableBuilder(
    column: $table.myMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memberCount => $composableBuilder(
    column: $table.memberCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poolBalance => $composableBuilder(
    column: $table.poolBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totalSavings => $composableBuilder(
    column: $table.totalSavings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeLoansPrincipal => $composableBuilder(
    column: $table.activeLoansPrincipal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contributionAmount => $composableBuilder(
    column: $table.contributionAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedGroupsTable> {
  $$CachedGroupsTableOrderingComposer({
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

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableLoans => $composableBuilder(
    column: $table.enableLoans,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myRole => $composableBuilder(
    column: $table.myRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myMembershipId => $composableBuilder(
    column: $table.myMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memberCount => $composableBuilder(
    column: $table.memberCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poolBalance => $composableBuilder(
    column: $table.poolBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totalSavings => $composableBuilder(
    column: $table.totalSavings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeLoansPrincipal => $composableBuilder(
    column: $table.activeLoansPrincipal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contributionAmount => $composableBuilder(
    column: $table.contributionAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedGroupsTable> {
  $$CachedGroupsTableAnnotationComposer({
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

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<bool> get enableLoans => $composableBuilder(
    column: $table.enableLoans,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get myRole =>
      $composableBuilder(column: $table.myRole, builder: (column) => column);

  GeneratedColumn<String> get myMembershipId => $composableBuilder(
    column: $table.myMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get memberCount => $composableBuilder(
    column: $table.memberCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get poolBalance => $composableBuilder(
    column: $table.poolBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get totalSavings => $composableBuilder(
    column: $table.totalSavings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeLoansPrincipal => $composableBuilder(
    column: $table.activeLoansPrincipal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contributionAmount => $composableBuilder(
    column: $table.contributionAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedGroupsTable,
          CachedGroup,
          $$CachedGroupsTableFilterComposer,
          $$CachedGroupsTableOrderingComposer,
          $$CachedGroupsTableAnnotationComposer,
          $$CachedGroupsTableCreateCompanionBuilder,
          $$CachedGroupsTableUpdateCompanionBuilder,
          (
            CachedGroup,
            BaseReferences<_$AppDatabase, $CachedGroupsTable, CachedGroup>,
          ),
          CachedGroup,
          PrefetchHooks Function()
        > {
  $$CachedGroupsTableTableManager(_$AppDatabase db, $CachedGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<bool> enableLoans = const Value.absent(),
                Value<String> inviteCode = const Value.absent(),
                Value<String> myRole = const Value.absent(),
                Value<String> myMembershipId = const Value.absent(),
                Value<int> memberCount = const Value.absent(),
                Value<String> poolBalance = const Value.absent(),
                Value<String> totalSavings = const Value.absent(),
                Value<String> activeLoansPrincipal = const Value.absent(),
                Value<String> contributionAmount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedGroupsCompanion(
                id: id,
                name: name,
                currency: currency,
                enableLoans: enableLoans,
                inviteCode: inviteCode,
                myRole: myRole,
                myMembershipId: myMembershipId,
                memberCount: memberCount,
                poolBalance: poolBalance,
                totalSavings: totalSavings,
                activeLoansPrincipal: activeLoansPrincipal,
                contributionAmount: contributionAmount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> currency = const Value.absent(),
                Value<bool> enableLoans = const Value.absent(),
                required String inviteCode,
                required String myRole,
                required String myMembershipId,
                Value<int> memberCount = const Value.absent(),
                Value<String> poolBalance = const Value.absent(),
                Value<String> totalSavings = const Value.absent(),
                Value<String> activeLoansPrincipal = const Value.absent(),
                Value<String> contributionAmount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedGroupsCompanion.insert(
                id: id,
                name: name,
                currency: currency,
                enableLoans: enableLoans,
                inviteCode: inviteCode,
                myRole: myRole,
                myMembershipId: myMembershipId,
                memberCount: memberCount,
                poolBalance: poolBalance,
                totalSavings: totalSavings,
                activeLoansPrincipal: activeLoansPrincipal,
                contributionAmount: contributionAmount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedGroupsTable, CachedGroup>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedGroupsTable,
                    CachedGroup
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedGroupsTable,
      CachedGroup,
      $$CachedGroupsTableFilterComposer,
      $$CachedGroupsTableOrderingComposer,
      $$CachedGroupsTableAnnotationComposer,
      $$CachedGroupsTableCreateCompanionBuilder,
      $$CachedGroupsTableUpdateCompanionBuilder,
      (
        CachedGroup,
        BaseReferences<_$AppDatabase, $CachedGroupsTable, CachedGroup>,
      ),
      CachedGroup,
      PrefetchHooks Function()
    >;
typedef $$CachedRulesTableCreateCompanionBuilder =
    CachedRulesCompanion Function({
      required String id,
      required String groupId,
      required String name,
      Value<String?> description,
      required String amount,
      Value<String> frequency,
      Value<bool> isMandatory,
      Value<bool> isMerryGoRound,
      Value<bool> isOptInLocked,
      Value<bool> isParticipating,
      Value<String> myPeriodContributed,
      Value<String> myTotalContributed,
      Value<String> myStatus,
      Value<int> participantCount,
      Value<String> expectedPerRound,
      Value<String> currentPeriodCollected,
      Value<int> totalHands,
      Value<int?> dueDayOfMonth,
      Value<int> gracePeriodDays,
      Value<String> lateFineAmount,
      Value<String> whatsappSummary,
      Value<String> memberContributionsJson,
      Value<String> slotsJson,
      Value<int> rowid,
    });
typedef $$CachedRulesTableUpdateCompanionBuilder =
    CachedRulesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> name,
      Value<String?> description,
      Value<String> amount,
      Value<String> frequency,
      Value<bool> isMandatory,
      Value<bool> isMerryGoRound,
      Value<bool> isOptInLocked,
      Value<bool> isParticipating,
      Value<String> myPeriodContributed,
      Value<String> myTotalContributed,
      Value<String> myStatus,
      Value<int> participantCount,
      Value<String> expectedPerRound,
      Value<String> currentPeriodCollected,
      Value<int> totalHands,
      Value<int?> dueDayOfMonth,
      Value<int> gracePeriodDays,
      Value<String> lateFineAmount,
      Value<String> whatsappSummary,
      Value<String> memberContributionsJson,
      Value<String> slotsJson,
      Value<int> rowid,
    });

class $$CachedRulesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedRulesTable> {
  $$CachedRulesTableFilterComposer({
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

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMandatory => $composableBuilder(
    column: $table.isMandatory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMerryGoRound => $composableBuilder(
    column: $table.isMerryGoRound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOptInLocked => $composableBuilder(
    column: $table.isOptInLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isParticipating => $composableBuilder(
    column: $table.isParticipating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myPeriodContributed => $composableBuilder(
    column: $table.myPeriodContributed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myTotalContributed => $composableBuilder(
    column: $table.myTotalContributed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myStatus => $composableBuilder(
    column: $table.myStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get participantCount => $composableBuilder(
    column: $table.participantCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedPerRound => $composableBuilder(
    column: $table.expectedPerRound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentPeriodCollected => $composableBuilder(
    column: $table.currentPeriodCollected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalHands => $composableBuilder(
    column: $table.totalHands,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDayOfMonth => $composableBuilder(
    column: $table.dueDayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gracePeriodDays => $composableBuilder(
    column: $table.gracePeriodDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lateFineAmount => $composableBuilder(
    column: $table.lateFineAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whatsappSummary => $composableBuilder(
    column: $table.whatsappSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberContributionsJson => $composableBuilder(
    column: $table.memberContributionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotsJson => $composableBuilder(
    column: $table.slotsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedRulesTable> {
  $$CachedRulesTableOrderingComposer({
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

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMandatory => $composableBuilder(
    column: $table.isMandatory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMerryGoRound => $composableBuilder(
    column: $table.isMerryGoRound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOptInLocked => $composableBuilder(
    column: $table.isOptInLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isParticipating => $composableBuilder(
    column: $table.isParticipating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myPeriodContributed => $composableBuilder(
    column: $table.myPeriodContributed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myTotalContributed => $composableBuilder(
    column: $table.myTotalContributed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myStatus => $composableBuilder(
    column: $table.myStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get participantCount => $composableBuilder(
    column: $table.participantCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedPerRound => $composableBuilder(
    column: $table.expectedPerRound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentPeriodCollected => $composableBuilder(
    column: $table.currentPeriodCollected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalHands => $composableBuilder(
    column: $table.totalHands,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDayOfMonth => $composableBuilder(
    column: $table.dueDayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gracePeriodDays => $composableBuilder(
    column: $table.gracePeriodDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lateFineAmount => $composableBuilder(
    column: $table.lateFineAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whatsappSummary => $composableBuilder(
    column: $table.whatsappSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberContributionsJson => $composableBuilder(
    column: $table.memberContributionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotsJson => $composableBuilder(
    column: $table.slotsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedRulesTable> {
  $$CachedRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<bool> get isMandatory => $composableBuilder(
    column: $table.isMandatory,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMerryGoRound => $composableBuilder(
    column: $table.isMerryGoRound,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOptInLocked => $composableBuilder(
    column: $table.isOptInLocked,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isParticipating => $composableBuilder(
    column: $table.isParticipating,
    builder: (column) => column,
  );

  GeneratedColumn<String> get myPeriodContributed => $composableBuilder(
    column: $table.myPeriodContributed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get myTotalContributed => $composableBuilder(
    column: $table.myTotalContributed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get myStatus =>
      $composableBuilder(column: $table.myStatus, builder: (column) => column);

  GeneratedColumn<int> get participantCount => $composableBuilder(
    column: $table.participantCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expectedPerRound => $composableBuilder(
    column: $table.expectedPerRound,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentPeriodCollected => $composableBuilder(
    column: $table.currentPeriodCollected,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalHands => $composableBuilder(
    column: $table.totalHands,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDayOfMonth => $composableBuilder(
    column: $table.dueDayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gracePeriodDays => $composableBuilder(
    column: $table.gracePeriodDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lateFineAmount => $composableBuilder(
    column: $table.lateFineAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get whatsappSummary => $composableBuilder(
    column: $table.whatsappSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get memberContributionsJson => $composableBuilder(
    column: $table.memberContributionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slotsJson =>
      $composableBuilder(column: $table.slotsJson, builder: (column) => column);
}

class $$CachedRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedRulesTable,
          CachedRule,
          $$CachedRulesTableFilterComposer,
          $$CachedRulesTableOrderingComposer,
          $$CachedRulesTableAnnotationComposer,
          $$CachedRulesTableCreateCompanionBuilder,
          $$CachedRulesTableUpdateCompanionBuilder,
          (
            CachedRule,
            BaseReferences<_$AppDatabase, $CachedRulesTable, CachedRule>,
          ),
          CachedRule,
          PrefetchHooks Function()
        > {
  $$CachedRulesTableTableManager(_$AppDatabase db, $CachedRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> amount = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<bool> isMandatory = const Value.absent(),
                Value<bool> isMerryGoRound = const Value.absent(),
                Value<bool> isOptInLocked = const Value.absent(),
                Value<bool> isParticipating = const Value.absent(),
                Value<String> myPeriodContributed = const Value.absent(),
                Value<String> myTotalContributed = const Value.absent(),
                Value<String> myStatus = const Value.absent(),
                Value<int> participantCount = const Value.absent(),
                Value<String> expectedPerRound = const Value.absent(),
                Value<String> currentPeriodCollected = const Value.absent(),
                Value<int> totalHands = const Value.absent(),
                Value<int?> dueDayOfMonth = const Value.absent(),
                Value<int> gracePeriodDays = const Value.absent(),
                Value<String> lateFineAmount = const Value.absent(),
                Value<String> whatsappSummary = const Value.absent(),
                Value<String> memberContributionsJson = const Value.absent(),
                Value<String> slotsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRulesCompanion(
                id: id,
                groupId: groupId,
                name: name,
                description: description,
                amount: amount,
                frequency: frequency,
                isMandatory: isMandatory,
                isMerryGoRound: isMerryGoRound,
                isOptInLocked: isOptInLocked,
                isParticipating: isParticipating,
                myPeriodContributed: myPeriodContributed,
                myTotalContributed: myTotalContributed,
                myStatus: myStatus,
                participantCount: participantCount,
                expectedPerRound: expectedPerRound,
                currentPeriodCollected: currentPeriodCollected,
                totalHands: totalHands,
                dueDayOfMonth: dueDayOfMonth,
                gracePeriodDays: gracePeriodDays,
                lateFineAmount: lateFineAmount,
                whatsappSummary: whatsappSummary,
                memberContributionsJson: memberContributionsJson,
                slotsJson: slotsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String name,
                Value<String?> description = const Value.absent(),
                required String amount,
                Value<String> frequency = const Value.absent(),
                Value<bool> isMandatory = const Value.absent(),
                Value<bool> isMerryGoRound = const Value.absent(),
                Value<bool> isOptInLocked = const Value.absent(),
                Value<bool> isParticipating = const Value.absent(),
                Value<String> myPeriodContributed = const Value.absent(),
                Value<String> myTotalContributed = const Value.absent(),
                Value<String> myStatus = const Value.absent(),
                Value<int> participantCount = const Value.absent(),
                Value<String> expectedPerRound = const Value.absent(),
                Value<String> currentPeriodCollected = const Value.absent(),
                Value<int> totalHands = const Value.absent(),
                Value<int?> dueDayOfMonth = const Value.absent(),
                Value<int> gracePeriodDays = const Value.absent(),
                Value<String> lateFineAmount = const Value.absent(),
                Value<String> whatsappSummary = const Value.absent(),
                Value<String> memberContributionsJson = const Value.absent(),
                Value<String> slotsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRulesCompanion.insert(
                id: id,
                groupId: groupId,
                name: name,
                description: description,
                amount: amount,
                frequency: frequency,
                isMandatory: isMandatory,
                isMerryGoRound: isMerryGoRound,
                isOptInLocked: isOptInLocked,
                isParticipating: isParticipating,
                myPeriodContributed: myPeriodContributed,
                myTotalContributed: myTotalContributed,
                myStatus: myStatus,
                participantCount: participantCount,
                expectedPerRound: expectedPerRound,
                currentPeriodCollected: currentPeriodCollected,
                totalHands: totalHands,
                dueDayOfMonth: dueDayOfMonth,
                gracePeriodDays: gracePeriodDays,
                lateFineAmount: lateFineAmount,
                whatsappSummary: whatsappSummary,
                memberContributionsJson: memberContributionsJson,
                slotsJson: slotsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedRulesTable, CachedRule>(table),
                  BaseReferences<_$AppDatabase, $CachedRulesTable, CachedRule>(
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

typedef $$CachedRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedRulesTable,
      CachedRule,
      $$CachedRulesTableFilterComposer,
      $$CachedRulesTableOrderingComposer,
      $$CachedRulesTableAnnotationComposer,
      $$CachedRulesTableCreateCompanionBuilder,
      $$CachedRulesTableUpdateCompanionBuilder,
      (
        CachedRule,
        BaseReferences<_$AppDatabase, $CachedRulesTable, CachedRule>,
      ),
      CachedRule,
      PrefetchHooks Function()
    >;
typedef $$CachedMemberSummariesTableCreateCompanionBuilder =
    CachedMemberSummariesCompanion Function({
      required String groupId,
      required String membershipId,
      Value<String> currency,
      Value<String> savingsBalance,
      Value<String> welfareBalance,
      Value<String> totalEquity,
      Value<String> activeLoanPrincipal,
      Value<String> unpaidFines,
      Value<String> monthlyContributionTarget,
      Value<bool> currentMonthPaid,
      Value<int> contributionStreakMonths,
      Value<String> nextDueDate,
      Value<String> sparklineJson,
      Value<String> activeLoansJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CachedMemberSummariesTableUpdateCompanionBuilder =
    CachedMemberSummariesCompanion Function({
      Value<String> groupId,
      Value<String> membershipId,
      Value<String> currency,
      Value<String> savingsBalance,
      Value<String> welfareBalance,
      Value<String> totalEquity,
      Value<String> activeLoanPrincipal,
      Value<String> unpaidFines,
      Value<String> monthlyContributionTarget,
      Value<bool> currentMonthPaid,
      Value<int> contributionStreakMonths,
      Value<String> nextDueDate,
      Value<String> sparklineJson,
      Value<String> activeLoansJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedMemberSummariesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedMemberSummariesTable> {
  $$CachedMemberSummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savingsBalance => $composableBuilder(
    column: $table.savingsBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get welfareBalance => $composableBuilder(
    column: $table.welfareBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totalEquity => $composableBuilder(
    column: $table.totalEquity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeLoanPrincipal => $composableBuilder(
    column: $table.activeLoanPrincipal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unpaidFines => $composableBuilder(
    column: $table.unpaidFines,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get monthlyContributionTarget => $composableBuilder(
    column: $table.monthlyContributionTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get currentMonthPaid => $composableBuilder(
    column: $table.currentMonthPaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contributionStreakMonths => $composableBuilder(
    column: $table.contributionStreakMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sparklineJson => $composableBuilder(
    column: $table.sparklineJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeLoansJson => $composableBuilder(
    column: $table.activeLoansJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMemberSummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedMemberSummariesTable> {
  $$CachedMemberSummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savingsBalance => $composableBuilder(
    column: $table.savingsBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get welfareBalance => $composableBuilder(
    column: $table.welfareBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totalEquity => $composableBuilder(
    column: $table.totalEquity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeLoanPrincipal => $composableBuilder(
    column: $table.activeLoanPrincipal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unpaidFines => $composableBuilder(
    column: $table.unpaidFines,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get monthlyContributionTarget => $composableBuilder(
    column: $table.monthlyContributionTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get currentMonthPaid => $composableBuilder(
    column: $table.currentMonthPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contributionStreakMonths => $composableBuilder(
    column: $table.contributionStreakMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sparklineJson => $composableBuilder(
    column: $table.sparklineJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeLoansJson => $composableBuilder(
    column: $table.activeLoansJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMemberSummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedMemberSummariesTable> {
  $$CachedMemberSummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get savingsBalance => $composableBuilder(
    column: $table.savingsBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get welfareBalance => $composableBuilder(
    column: $table.welfareBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get totalEquity => $composableBuilder(
    column: $table.totalEquity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeLoanPrincipal => $composableBuilder(
    column: $table.activeLoanPrincipal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unpaidFines => $composableBuilder(
    column: $table.unpaidFines,
    builder: (column) => column,
  );

  GeneratedColumn<String> get monthlyContributionTarget => $composableBuilder(
    column: $table.monthlyContributionTarget,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get currentMonthPaid => $composableBuilder(
    column: $table.currentMonthPaid,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contributionStreakMonths => $composableBuilder(
    column: $table.contributionStreakMonths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sparklineJson => $composableBuilder(
    column: $table.sparklineJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeLoansJson => $composableBuilder(
    column: $table.activeLoansJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedMemberSummariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedMemberSummariesTable,
          CachedMemberSummary,
          $$CachedMemberSummariesTableFilterComposer,
          $$CachedMemberSummariesTableOrderingComposer,
          $$CachedMemberSummariesTableAnnotationComposer,
          $$CachedMemberSummariesTableCreateCompanionBuilder,
          $$CachedMemberSummariesTableUpdateCompanionBuilder,
          (
            CachedMemberSummary,
            BaseReferences<
              _$AppDatabase,
              $CachedMemberSummariesTable,
              CachedMemberSummary
            >,
          ),
          CachedMemberSummary,
          PrefetchHooks Function()
        > {
  $$CachedMemberSummariesTableTableManager(
    _$AppDatabase db,
    $CachedMemberSummariesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMemberSummariesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedMemberSummariesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedMemberSummariesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> groupId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> savingsBalance = const Value.absent(),
                Value<String> welfareBalance = const Value.absent(),
                Value<String> totalEquity = const Value.absent(),
                Value<String> activeLoanPrincipal = const Value.absent(),
                Value<String> unpaidFines = const Value.absent(),
                Value<String> monthlyContributionTarget = const Value.absent(),
                Value<bool> currentMonthPaid = const Value.absent(),
                Value<int> contributionStreakMonths = const Value.absent(),
                Value<String> nextDueDate = const Value.absent(),
                Value<String> sparklineJson = const Value.absent(),
                Value<String> activeLoansJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMemberSummariesCompanion(
                groupId: groupId,
                membershipId: membershipId,
                currency: currency,
                savingsBalance: savingsBalance,
                welfareBalance: welfareBalance,
                totalEquity: totalEquity,
                activeLoanPrincipal: activeLoanPrincipal,
                unpaidFines: unpaidFines,
                monthlyContributionTarget: monthlyContributionTarget,
                currentMonthPaid: currentMonthPaid,
                contributionStreakMonths: contributionStreakMonths,
                nextDueDate: nextDueDate,
                sparklineJson: sparklineJson,
                activeLoansJson: activeLoansJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String groupId,
                required String membershipId,
                Value<String> currency = const Value.absent(),
                Value<String> savingsBalance = const Value.absent(),
                Value<String> welfareBalance = const Value.absent(),
                Value<String> totalEquity = const Value.absent(),
                Value<String> activeLoanPrincipal = const Value.absent(),
                Value<String> unpaidFines = const Value.absent(),
                Value<String> monthlyContributionTarget = const Value.absent(),
                Value<bool> currentMonthPaid = const Value.absent(),
                Value<int> contributionStreakMonths = const Value.absent(),
                Value<String> nextDueDate = const Value.absent(),
                Value<String> sparklineJson = const Value.absent(),
                Value<String> activeLoansJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMemberSummariesCompanion.insert(
                groupId: groupId,
                membershipId: membershipId,
                currency: currency,
                savingsBalance: savingsBalance,
                welfareBalance: welfareBalance,
                totalEquity: totalEquity,
                activeLoanPrincipal: activeLoanPrincipal,
                unpaidFines: unpaidFines,
                monthlyContributionTarget: monthlyContributionTarget,
                currentMonthPaid: currentMonthPaid,
                contributionStreakMonths: contributionStreakMonths,
                nextDueDate: nextDueDate,
                sparklineJson: sparklineJson,
                activeLoansJson: activeLoansJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMemberSummariesTable, CachedMemberSummary>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedMemberSummariesTable,
                    CachedMemberSummary
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMemberSummariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedMemberSummariesTable,
      CachedMemberSummary,
      $$CachedMemberSummariesTableFilterComposer,
      $$CachedMemberSummariesTableOrderingComposer,
      $$CachedMemberSummariesTableAnnotationComposer,
      $$CachedMemberSummariesTableCreateCompanionBuilder,
      $$CachedMemberSummariesTableUpdateCompanionBuilder,
      (
        CachedMemberSummary,
        BaseReferences<
          _$AppDatabase,
          $CachedMemberSummariesTable,
          CachedMemberSummary
        >,
      ),
      CachedMemberSummary,
      PrefetchHooks Function()
    >;
typedef $$CachedMembersTableCreateCompanionBuilder =
    CachedMembersCompanion Function({
      required String id,
      required String groupId,
      required String fullName,
      required String phone,
      required String role,
      Value<String> savings,
      Value<String> loanPrincipal,
      Value<int> rowid,
    });
typedef $$CachedMembersTableUpdateCompanionBuilder =
    CachedMembersCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> fullName,
      Value<String> phone,
      Value<String> role,
      Value<String> savings,
      Value<String> loanPrincipal,
      Value<int> rowid,
    });

class $$CachedMembersTableFilterComposer
    extends Composer<_$AppDatabase, $CachedMembersTable> {
  $$CachedMembersTableFilterComposer({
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

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savings => $composableBuilder(
    column: $table.savings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loanPrincipal => $composableBuilder(
    column: $table.loanPrincipal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedMembersTable> {
  $$CachedMembersTableOrderingComposer({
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

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savings => $composableBuilder(
    column: $table.savings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loanPrincipal => $composableBuilder(
    column: $table.loanPrincipal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedMembersTable> {
  $$CachedMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get savings =>
      $composableBuilder(column: $table.savings, builder: (column) => column);

  GeneratedColumn<String> get loanPrincipal => $composableBuilder(
    column: $table.loanPrincipal,
    builder: (column) => column,
  );
}

class $$CachedMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedMembersTable,
          CachedMember,
          $$CachedMembersTableFilterComposer,
          $$CachedMembersTableOrderingComposer,
          $$CachedMembersTableAnnotationComposer,
          $$CachedMembersTableCreateCompanionBuilder,
          $$CachedMembersTableUpdateCompanionBuilder,
          (
            CachedMember,
            BaseReferences<_$AppDatabase, $CachedMembersTable, CachedMember>,
          ),
          CachedMember,
          PrefetchHooks Function()
        > {
  $$CachedMembersTableTableManager(_$AppDatabase db, $CachedMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> savings = const Value.absent(),
                Value<String> loanPrincipal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMembersCompanion(
                id: id,
                groupId: groupId,
                fullName: fullName,
                phone: phone,
                role: role,
                savings: savings,
                loanPrincipal: loanPrincipal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String fullName,
                required String phone,
                required String role,
                Value<String> savings = const Value.absent(),
                Value<String> loanPrincipal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMembersCompanion.insert(
                id: id,
                groupId: groupId,
                fullName: fullName,
                phone: phone,
                role: role,
                savings: savings,
                loanPrincipal: loanPrincipal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMembersTable, CachedMember>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedMembersTable,
                    CachedMember
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedMembersTable,
      CachedMember,
      $$CachedMembersTableFilterComposer,
      $$CachedMembersTableOrderingComposer,
      $$CachedMembersTableAnnotationComposer,
      $$CachedMembersTableCreateCompanionBuilder,
      $$CachedMembersTableUpdateCompanionBuilder,
      (
        CachedMember,
        BaseReferences<_$AppDatabase, $CachedMembersTable, CachedMember>,
      ),
      CachedMember,
      PrefetchHooks Function()
    >;
typedef $$CachedContributionsTableCreateCompanionBuilder =
    CachedContributionsCompanion Function({
      required String id,
      required String groupId,
      required String memberName,
      required String category,
      required String amount,
      required String periodMonth,
      required String paymentMethod,
      Value<String?> externalRef,
      required DateTime paidAt,
      Value<String> syncStatus,
      required String idempotencyKey,
      Value<int> rowid,
    });
typedef $$CachedContributionsTableUpdateCompanionBuilder =
    CachedContributionsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> memberName,
      Value<String> category,
      Value<String> amount,
      Value<String> periodMonth,
      Value<String> paymentMethod,
      Value<String?> externalRef,
      Value<DateTime> paidAt,
      Value<String> syncStatus,
      Value<String> idempotencyKey,
      Value<int> rowid,
    });

class $$CachedContributionsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedContributionsTable> {
  $$CachedContributionsTableFilterComposer({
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

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberName => $composableBuilder(
    column: $table.memberName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodMonth => $composableBuilder(
    column: $table.periodMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedContributionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedContributionsTable> {
  $$CachedContributionsTableOrderingComposer({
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

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberName => $composableBuilder(
    column: $table.memberName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodMonth => $composableBuilder(
    column: $table.periodMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedContributionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedContributionsTable> {
  $$CachedContributionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get memberName => $composableBuilder(
    column: $table.memberName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get periodMonth => $composableBuilder(
    column: $table.periodMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );
}

class $$CachedContributionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedContributionsTable,
          CachedContribution,
          $$CachedContributionsTableFilterComposer,
          $$CachedContributionsTableOrderingComposer,
          $$CachedContributionsTableAnnotationComposer,
          $$CachedContributionsTableCreateCompanionBuilder,
          $$CachedContributionsTableUpdateCompanionBuilder,
          (
            CachedContribution,
            BaseReferences<
              _$AppDatabase,
              $CachedContributionsTable,
              CachedContribution
            >,
          ),
          CachedContribution,
          PrefetchHooks Function()
        > {
  $$CachedContributionsTableTableManager(
    _$AppDatabase db,
    $CachedContributionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedContributionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedContributionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedContributionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> memberName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> amount = const Value.absent(),
                Value<String> periodMonth = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String?> externalRef = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedContributionsCompanion(
                id: id,
                groupId: groupId,
                memberName: memberName,
                category: category,
                amount: amount,
                periodMonth: periodMonth,
                paymentMethod: paymentMethod,
                externalRef: externalRef,
                paidAt: paidAt,
                syncStatus: syncStatus,
                idempotencyKey: idempotencyKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String memberName,
                required String category,
                required String amount,
                required String periodMonth,
                required String paymentMethod,
                Value<String?> externalRef = const Value.absent(),
                required DateTime paidAt,
                Value<String> syncStatus = const Value.absent(),
                required String idempotencyKey,
                Value<int> rowid = const Value.absent(),
              }) => CachedContributionsCompanion.insert(
                id: id,
                groupId: groupId,
                memberName: memberName,
                category: category,
                amount: amount,
                periodMonth: periodMonth,
                paymentMethod: paymentMethod,
                externalRef: externalRef,
                paidAt: paidAt,
                syncStatus: syncStatus,
                idempotencyKey: idempotencyKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedContributionsTable, CachedContribution>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedContributionsTable,
                    CachedContribution
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedContributionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedContributionsTable,
      CachedContribution,
      $$CachedContributionsTableFilterComposer,
      $$CachedContributionsTableOrderingComposer,
      $$CachedContributionsTableAnnotationComposer,
      $$CachedContributionsTableCreateCompanionBuilder,
      $$CachedContributionsTableUpdateCompanionBuilder,
      (
        CachedContribution,
        BaseReferences<
          _$AppDatabase,
          $CachedContributionsTable,
          CachedContribution
        >,
      ),
      CachedContribution,
      PrefetchHooks Function()
    >;
typedef $$CachedMeetingsTableCreateCompanionBuilder =
    CachedMeetingsCompanion Function({
      required String id,
      required String groupId,
      required String title,
      required DateTime scheduledAt,
      Value<String?> location,
      Value<String?> minutes,
      Value<String> attendancesJson,
      Value<String> syncStatus,
      required String idempotencyKey,
      Value<int> rowid,
    });
typedef $$CachedMeetingsTableUpdateCompanionBuilder =
    CachedMeetingsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> title,
      Value<DateTime> scheduledAt,
      Value<String?> location,
      Value<String?> minutes,
      Value<String> attendancesJson,
      Value<String> syncStatus,
      Value<String> idempotencyKey,
      Value<int> rowid,
    });

class $$CachedMeetingsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedMeetingsTable> {
  $$CachedMeetingsTableFilterComposer({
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

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attendancesJson => $composableBuilder(
    column: $table.attendancesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMeetingsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedMeetingsTable> {
  $$CachedMeetingsTableOrderingComposer({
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

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attendancesJson => $composableBuilder(
    column: $table.attendancesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMeetingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedMeetingsTable> {
  $$CachedMeetingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get attendancesJson => $composableBuilder(
    column: $table.attendancesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );
}

class $$CachedMeetingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedMeetingsTable,
          CachedMeeting,
          $$CachedMeetingsTableFilterComposer,
          $$CachedMeetingsTableOrderingComposer,
          $$CachedMeetingsTableAnnotationComposer,
          $$CachedMeetingsTableCreateCompanionBuilder,
          $$CachedMeetingsTableUpdateCompanionBuilder,
          (
            CachedMeeting,
            BaseReferences<_$AppDatabase, $CachedMeetingsTable, CachedMeeting>,
          ),
          CachedMeeting,
          PrefetchHooks Function()
        > {
  $$CachedMeetingsTableTableManager(
    _$AppDatabase db,
    $CachedMeetingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMeetingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMeetingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMeetingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> minutes = const Value.absent(),
                Value<String> attendancesJson = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMeetingsCompanion(
                id: id,
                groupId: groupId,
                title: title,
                scheduledAt: scheduledAt,
                location: location,
                minutes: minutes,
                attendancesJson: attendancesJson,
                syncStatus: syncStatus,
                idempotencyKey: idempotencyKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String title,
                required DateTime scheduledAt,
                Value<String?> location = const Value.absent(),
                Value<String?> minutes = const Value.absent(),
                Value<String> attendancesJson = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                required String idempotencyKey,
                Value<int> rowid = const Value.absent(),
              }) => CachedMeetingsCompanion.insert(
                id: id,
                groupId: groupId,
                title: title,
                scheduledAt: scheduledAt,
                location: location,
                minutes: minutes,
                attendancesJson: attendancesJson,
                syncStatus: syncStatus,
                idempotencyKey: idempotencyKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMeetingsTable, CachedMeeting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedMeetingsTable,
                    CachedMeeting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMeetingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedMeetingsTable,
      CachedMeeting,
      $$CachedMeetingsTableFilterComposer,
      $$CachedMeetingsTableOrderingComposer,
      $$CachedMeetingsTableAnnotationComposer,
      $$CachedMeetingsTableCreateCompanionBuilder,
      $$CachedMeetingsTableUpdateCompanionBuilder,
      (
        CachedMeeting,
        BaseReferences<_$AppDatabase, $CachedMeetingsTable, CachedMeeting>,
      ),
      CachedMeeting,
      PrefetchHooks Function()
    >;
typedef $$PendingSyncOpsTableCreateCompanionBuilder =
    PendingSyncOpsCompanion Function({
      Value<int> id,
      required String idempotencyKey,
      required String groupId,
      required String entityType,
      required String localEntityId,
      required String endpoint,
      required String httpMethod,
      required String payloadJson,
      Value<String> status,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<DateTime> createdAt,
    });
typedef $$PendingSyncOpsTableUpdateCompanionBuilder =
    PendingSyncOpsCompanion Function({
      Value<int> id,
      Value<String> idempotencyKey,
      Value<String> groupId,
      Value<String> entityType,
      Value<String> localEntityId,
      Value<String> endpoint,
      Value<String> httpMethod,
      Value<String> payloadJson,
      Value<String> status,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<DateTime> createdAt,
    });

class $$PendingSyncOpsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableFilterComposer({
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

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localEntityId => $composableBuilder(
    column: $table.localEntityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get httpMethod => $composableBuilder(
    column: $table.httpMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingSyncOpsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableOrderingComposer({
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

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localEntityId => $composableBuilder(
    column: $table.localEntityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get httpMethod => $composableBuilder(
    column: $table.httpMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingSyncOpsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localEntityId => $composableBuilder(
    column: $table.localEntityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endpoint =>
      $composableBuilder(column: $table.endpoint, builder: (column) => column);

  GeneratedColumn<String> get httpMethod => $composableBuilder(
    column: $table.httpMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingSyncOpsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingSyncOpsTable,
          PendingSyncOp,
          $$PendingSyncOpsTableFilterComposer,
          $$PendingSyncOpsTableOrderingComposer,
          $$PendingSyncOpsTableAnnotationComposer,
          $$PendingSyncOpsTableCreateCompanionBuilder,
          $$PendingSyncOpsTableUpdateCompanionBuilder,
          (
            PendingSyncOp,
            BaseReferences<_$AppDatabase, $PendingSyncOpsTable, PendingSyncOp>,
          ),
          PendingSyncOp,
          PrefetchHooks Function()
        > {
  $$PendingSyncOpsTableTableManager(
    _$AppDatabase db,
    $PendingSyncOpsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSyncOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSyncOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingSyncOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> localEntityId = const Value.absent(),
                Value<String> endpoint = const Value.absent(),
                Value<String> httpMethod = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PendingSyncOpsCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                groupId: groupId,
                entityType: entityType,
                localEntityId: localEntityId,
                endpoint: endpoint,
                httpMethod: httpMethod,
                payloadJson: payloadJson,
                status: status,
                retryCount: retryCount,
                lastError: lastError,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String groupId,
                required String entityType,
                required String localEntityId,
                required String endpoint,
                required String httpMethod,
                required String payloadJson,
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PendingSyncOpsCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                groupId: groupId,
                entityType: entityType,
                localEntityId: localEntityId,
                endpoint: endpoint,
                httpMethod: httpMethod,
                payloadJson: payloadJson,
                status: status,
                retryCount: retryCount,
                lastError: lastError,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingSyncOpsTable, PendingSyncOp>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingSyncOpsTable,
                    PendingSyncOp
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingSyncOpsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingSyncOpsTable,
      PendingSyncOp,
      $$PendingSyncOpsTableFilterComposer,
      $$PendingSyncOpsTableOrderingComposer,
      $$PendingSyncOpsTableAnnotationComposer,
      $$PendingSyncOpsTableCreateCompanionBuilder,
      $$PendingSyncOpsTableUpdateCompanionBuilder,
      (
        PendingSyncOp,
        BaseReferences<_$AppDatabase, $PendingSyncOpsTable, PendingSyncOp>,
      ),
      PendingSyncOp,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedGroupsTableTableManager get cachedGroups =>
      $$CachedGroupsTableTableManager(_db, _db.cachedGroups);
  $$CachedRulesTableTableManager get cachedRules =>
      $$CachedRulesTableTableManager(_db, _db.cachedRules);
  $$CachedMemberSummariesTableTableManager get cachedMemberSummaries =>
      $$CachedMemberSummariesTableTableManager(_db, _db.cachedMemberSummaries);
  $$CachedMembersTableTableManager get cachedMembers =>
      $$CachedMembersTableTableManager(_db, _db.cachedMembers);
  $$CachedContributionsTableTableManager get cachedContributions =>
      $$CachedContributionsTableTableManager(_db, _db.cachedContributions);
  $$CachedMeetingsTableTableManager get cachedMeetings =>
      $$CachedMeetingsTableTableManager(_db, _db.cachedMeetings);
  $$PendingSyncOpsTableTableManager get pendingSyncOps =>
      $$PendingSyncOpsTableTableManager(_db, _db.pendingSyncOps);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'59cce38d45eeaba199eddd097d8e149d66f9f3e1';
