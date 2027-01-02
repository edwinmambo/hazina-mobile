import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

class CachedGroups extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get currency => text().withDefault(const Constant('KES'))();
  BoolColumn get enableLoans => boolean().withDefault(const Constant(true))();
  TextColumn get inviteCode => text()();
  TextColumn get myRole => text()();
  TextColumn get myMembershipId => text()();
  IntColumn get memberCount => integer().withDefault(const Constant(1))();
  TextColumn get poolBalance => text().withDefault(const Constant('0.00'))();
  TextColumn get totalSavings => text().withDefault(const Constant('0.00'))();
  TextColumn get activeLoansPrincipal => text().withDefault(const Constant('0.00'))();
  TextColumn get operatingExpenses => text().withDefault(const Constant('0.00'))();
  TextColumn get contributionAmount => text().withDefault(const Constant('1000.00'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedRules extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get amount => text()();
  TextColumn get frequency => text().withDefault(const Constant('MONTHLY'))();
  BoolColumn get isMandatory => boolean().withDefault(const Constant(true))();
  BoolColumn get isMerryGoRound => boolean().withDefault(const Constant(false))();
  BoolColumn get isOptInLocked => boolean().withDefault(const Constant(false))();
  BoolColumn get isParticipating => boolean().withDefault(const Constant(true))();
  TextColumn get myPeriodContributed => text().withDefault(const Constant('0.00'))();
  TextColumn get myTotalContributed => text().withDefault(const Constant('0.00'))();
  TextColumn get myStatus => text().withDefault(const Constant('PENDING'))();
  IntColumn get participantCount => integer().withDefault(const Constant(0))();
  TextColumn get expectedPerRound => text().withDefault(const Constant('0.00'))();
  TextColumn get currentPeriodCollected => text().withDefault(const Constant('0.00'))();
  IntColumn get totalHands => integer().withDefault(const Constant(0))();
  IntColumn get dueDayOfMonth => integer().nullable()();
  IntColumn get gracePeriodDays => integer().withDefault(const Constant(0))();
  TextColumn get lateFineAmount => text().withDefault(const Constant('0.00'))();
  TextColumn get whatsappSummary => text().withDefault(const Constant(''))();
  TextColumn get memberContributionsJson => text().withDefault(const Constant('[]'))();
  TextColumn get slotsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedMemberSummaries extends Table {
  TextColumn get groupId => text()();
  TextColumn get membershipId => text()();
  TextColumn get currency => text().withDefault(const Constant('KES'))();
  TextColumn get savingsBalance => text().withDefault(const Constant('0.00'))();
  TextColumn get welfareBalance => text().withDefault(const Constant('0.00'))();
  TextColumn get totalEquity => text().withDefault(const Constant('0.00'))();
  TextColumn get activeLoanPrincipal => text().withDefault(const Constant('0.00'))();
  TextColumn get unpaidFines => text().withDefault(const Constant('0.00'))();
  TextColumn get monthlyContributionTarget => text().withDefault(const Constant('1000.00'))();
  BoolColumn get currentMonthPaid => boolean().withDefault(const Constant(false))();
  IntColumn get contributionStreakMonths => integer().withDefault(const Constant(0))();
  TextColumn get nextDueDate => text().withDefault(const Constant(''))();
  TextColumn get sparklineJson => text().withDefault(const Constant('[]'))();
  TextColumn get activeLoansJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {groupId};
}

class CachedMembers extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get fullName => text()();
  TextColumn get phone => text()();
  TextColumn get role => text()();
  TextColumn get savings => text().withDefault(const Constant('0.00'))();
  TextColumn get loanPrincipal => text().withDefault(const Constant('0.00'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedContributions extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get memberName => text()();
  TextColumn get category => text()();
  TextColumn get amount => text()();
  TextColumn get periodMonth => text()();
  TextColumn get paymentMethod => text()();
  TextColumn get externalRef => text().nullable()();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();
  TextColumn get idempotencyKey => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedMeetings extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get title => text()();
  DateTimeColumn get scheduledAt => dateTime()();
  TextColumn get location => text().nullable()();
  TextColumn get minutes => text().nullable()();
  TextColumn get attendancesJson => text().withDefault(const Constant('[]'))();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();
  TextColumn get idempotencyKey => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PendingSyncOps extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get groupId => text()();
  TextColumn get entityType => text()();
  TextColumn get localEntityId => text()();
  TextColumn get endpoint => text()();
  TextColumn get httpMethod => text()();
  TextColumn get payloadJson => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    CachedGroups,
    CachedRules,
    CachedMemberSummaries,
    CachedMembers,
    CachedContributions,
    CachedMeetings,
    PendingSyncOps,
  ],
)
class AppDatabase extends _$AppDatabase {
  new([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      for (final table in allTables) {
        if (table.actualTableName == pendingSyncOps.actualTableName) continue;
        await m.deleteTable(table.actualTableName);
      }
      for (final table in allTables) {
        if (table.actualTableName == pendingSyncOps.actualTableName) continue;
        await m.createTable(table);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'hazina_offline_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  Stream<List<CachedGroup>> watchGroups() {
    return (select(cachedGroups)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Stream<CachedGroup?> watchGroupById(String groupId) {
    return (select(cachedGroups)..where((t) => t.id.equals(groupId))).watchSingleOrNull();
  }

  Future<void> upsertGroups(List<CachedGroupsCompanion> rows) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(cachedGroups, rows);
    });
  }

  Future<void> deleteLocalGroup(String groupId) async {
    await transaction(() async {
      await (delete(cachedRules)..where((t) => t.groupId.equals(groupId))).go();
      await (delete(cachedMembers)..where((t) => t.groupId.equals(groupId))).go();
      await (delete(cachedMemberSummaries)..where((t) => t.groupId.equals(groupId))).go();
      await (delete(cachedGroups)..where((t) => t.id.equals(groupId))).go();
    });
  }

  Stream<List<CachedRule>> watchRules(String groupId) {
    return (select(cachedRules)..where((t) => t.groupId.equals(groupId))).watch();
  }

  Future<void> replaceRules(String groupId, List<CachedRulesCompanion> rows) async {
    await transaction(() async {
      await (delete(cachedRules)..where((t) => t.groupId.equals(groupId))).go();
      if (rows.isNotEmpty) {
        await batch((b) => b.insertAllOnConflictUpdate(cachedRules, rows));
      }
    });
  }

  Stream<CachedMemberSummary?> watchMemberSummary(String groupId) {
    return (select(
      cachedMemberSummaries,
    )..where((t) => t.groupId.equals(groupId))).watchSingleOrNull();
  }

  Future<void> upsertMemberSummary(CachedMemberSummariesCompanion row) async {
    await into(cachedMemberSummaries).insertOnConflictUpdate(row);
  }

  Stream<List<CachedMember>> watchMembers(String groupId) {
    return (select(cachedMembers)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([(t) => OrderingTerm.asc(t.fullName)]))
        .watch();
  }

  Future<void> replaceMembers(String groupId, List<CachedMembersCompanion> rows) async {
    await transaction(() async {
      await (delete(cachedMembers)..where((t) => t.groupId.equals(groupId))).go();
      if (rows.isNotEmpty) {
        await batch((b) => b.insertAllOnConflictUpdate(cachedMembers, rows));
      }
    });
  }

  Stream<List<CachedContribution>> watchContributions(String groupId) {
    return (select(cachedContributions)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([(t) => OrderingTerm.desc(t.paidAt)]))
        .watch();
  }

  Future<void> replaceSyncedContributions(
    String groupId,
    List<CachedContributionsCompanion> rows,
  ) async {
    await transaction(() async {
      await (delete(
        cachedContributions,
      )..where((t) => t.groupId.equals(groupId) & t.syncStatus.equals('synced'))).go();
      if (rows.isNotEmpty) {
        await batch((b) => b.insertAllOnConflictUpdate(cachedContributions, rows));
      }
    });
  }

  Future<void> upsertLocalContribution(CachedContributionsCompanion row) async {
    await into(cachedContributions).insertOnConflictUpdate(row);
  }

  Stream<List<CachedMeeting>> watchMeetings(String groupId) {
    return (select(cachedMeetings)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([(t) => OrderingTerm.desc(t.scheduledAt)]))
        .watch();
  }

  Future<void> replaceSyncedMeetings(String groupId, List<CachedMeetingsCompanion> rows) async {
    await transaction(() async {
      await (delete(
        cachedMeetings,
      )..where((t) => t.groupId.equals(groupId) & t.syncStatus.equals('synced'))).go();
      if (rows.isNotEmpty) {
        await batch((b) => b.insertAllOnConflictUpdate(cachedMeetings, rows));
      }
    });
  }

  Future<void> upsertLocalMeeting(CachedMeetingsCompanion row) async {
    await into(cachedMeetings).insertOnConflictUpdate(row);
  }

  Stream<List<PendingSyncOp>> watchPendingSyncOps() {
    return (select(pendingSyncOps)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();
  }

  Future<List<PendingSyncOp>> getOutboxQueue() {
    return (select(pendingSyncOps)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<void> enqueueSyncOp(PendingSyncOpsCompanion op) async {
    await into(pendingSyncOps).insertOnConflictUpdate(op);
  }

  Future<void> markSyncOpCompleted(PendingSyncOp op) async {
    await transaction(() async {
      await (delete(pendingSyncOps)..where((t) => t.id.equals(op.id))).go();
      if (op.entityType == 'CONTRIBUTION') {
        await (update(cachedContributions)..where((t) => t.id.equals(op.localEntityId))).write(
          const CachedContributionsCompanion(syncStatus: Value('synced')),
        );
      } else if (op.entityType.startsWith('MEETING')) {
        await (update(cachedMeetings)..where((t) => t.id.equals(op.localEntityId))).write(
          const CachedMeetingsCompanion(syncStatus: Value('synced')),
        );
      }
    });
  }

  Future<void> markSyncOpFailed(PendingSyncOp op, String errorMessage) async {
    await transaction(() async {
      await (update(pendingSyncOps)..where((t) => t.id.equals(op.id))).write(
        PendingSyncOpsCompanion(
          status: const Value('failed'),
          retryCount: Value(op.retryCount + 1),
          lastError: Value(errorMessage),
        ),
      );
      if (op.entityType == 'CONTRIBUTION') {
        await (update(cachedContributions)..where((t) => t.id.equals(op.localEntityId))).write(
          const CachedContributionsCompanion(syncStatus: Value('failed')),
        );
      } else if (op.entityType.startsWith('MEETING')) {
        await (update(cachedMeetings)..where((t) => t.id.equals(op.localEntityId))).write(
          const CachedMeetingsCompanion(syncStatus: Value('failed')),
        );
      }
    });
  }

  Future<void> clearAllCaches() async {
    await transaction(() async {
      await delete(pendingSyncOps).go();
      await delete(cachedRules).go();
      await delete(cachedContributions).go();
      await delete(cachedMeetings).go();
      await delete(cachedMembers).go();
      await delete(cachedMemberSummaries).go();
      await delete(cachedGroups).go();
    });
  }
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
