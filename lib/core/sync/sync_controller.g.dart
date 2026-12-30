// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pendingSyncOpsStream)
final pendingSyncOpsStreamProvider = PendingSyncOpsStreamProvider._();

final class PendingSyncOpsStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SyncOpItem>>,
          List<SyncOpItem>,
          Stream<List<SyncOpItem>>
        >
    with $FutureModifier<List<SyncOpItem>>, $StreamProvider<List<SyncOpItem>> {
  PendingSyncOpsStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingSyncOpsStreamProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingSyncOpsStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<SyncOpItem>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<SyncOpItem>> create(Ref ref) {
    return pendingSyncOpsStream(ref);
  }
}

String _$pendingSyncOpsStreamHash() => r'40836486c3d38e027b90641e4a1f14ac3cbc04b3';

@ProviderFor(groupRulesStream)
final groupRulesStreamProvider = GroupRulesStreamFamily._();

final class GroupRulesStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RulePotItem>>,
          List<RulePotItem>,
          Stream<List<RulePotItem>>
        >
    with $FutureModifier<List<RulePotItem>>, $StreamProvider<List<RulePotItem>> {
  GroupRulesStreamProvider._({
    required GroupRulesStreamFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupRulesStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupRulesStreamHash();

  @override
  String toString() {
    return r'groupRulesStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<RulePotItem>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<RulePotItem>> create(Ref ref) {
    final argument = this.argument as String;
    return groupRulesStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupRulesStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupRulesStreamHash() => r'608b61ea9592858e99d4a3fb6e0c4e60405862e1';

final class GroupRulesStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<RulePotItem>>, String> {
  GroupRulesStreamFamily._()
    : super(
        retry: null,
        name: r'groupRulesStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GroupRulesStreamProvider call(String groupId) =>
      GroupRulesStreamProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupRulesStreamProvider';
}

@ProviderFor(activeGroupOverview)
final activeGroupOverviewProvider = ActiveGroupOverviewFamily._();

final class ActiveGroupOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupOverviewItem?>,
          GroupOverviewItem?,
          Stream<GroupOverviewItem?>
        >
    with $FutureModifier<GroupOverviewItem?>, $StreamProvider<GroupOverviewItem?> {
  ActiveGroupOverviewProvider._({
    required ActiveGroupOverviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'activeGroupOverviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$activeGroupOverviewHash();

  @override
  String toString() {
    return r'activeGroupOverviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<GroupOverviewItem?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<GroupOverviewItem?> create(Ref ref) {
    final argument = this.argument as String;
    return activeGroupOverview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ActiveGroupOverviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activeGroupOverviewHash() => r'3cf9ef0d7a852a79fba898051d6ec5473367c941';

final class ActiveGroupOverviewFamily extends $Family
    with $FunctionalFamilyOverride<Stream<GroupOverviewItem?>, String> {
  ActiveGroupOverviewFamily._()
    : super(
        retry: null,
        name: r'activeGroupOverviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ActiveGroupOverviewProvider call(String groupId) =>
      ActiveGroupOverviewProvider._(argument: groupId, from: this);

  @override
  String toString() => r'activeGroupOverviewProvider';
}

@ProviderFor(activeMemberSummary)
final activeMemberSummaryProvider = ActiveMemberSummaryFamily._();

final class ActiveMemberSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<MemberSummaryItem?>,
          MemberSummaryItem?,
          Stream<MemberSummaryItem?>
        >
    with $FutureModifier<MemberSummaryItem?>, $StreamProvider<MemberSummaryItem?> {
  ActiveMemberSummaryProvider._({
    required ActiveMemberSummaryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'activeMemberSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$activeMemberSummaryHash();

  @override
  String toString() {
    return r'activeMemberSummaryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<MemberSummaryItem?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<MemberSummaryItem?> create(Ref ref) {
    final argument = this.argument as String;
    return activeMemberSummary(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ActiveMemberSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activeMemberSummaryHash() => r'f5c9a6b0cbfe61b1456377aba619c5278e89ae7e';

final class ActiveMemberSummaryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<MemberSummaryItem?>, String> {
  ActiveMemberSummaryFamily._()
    : super(
        retry: null,
        name: r'activeMemberSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ActiveMemberSummaryProvider call(String groupId) =>
      ActiveMemberSummaryProvider._(argument: groupId, from: this);

  @override
  String toString() => r'activeMemberSummaryProvider';
}

@ProviderFor(groupMembersStream)
final groupMembersStreamProvider = GroupMembersStreamFamily._();

final class GroupMembersStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MemberItem>>,
          List<MemberItem>,
          Stream<List<MemberItem>>
        >
    with $FutureModifier<List<MemberItem>>, $StreamProvider<List<MemberItem>> {
  GroupMembersStreamProvider._({
    required GroupMembersStreamFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupMembersStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupMembersStreamHash();

  @override
  String toString() {
    return r'groupMembersStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<MemberItem>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<MemberItem>> create(Ref ref) {
    final argument = this.argument as String;
    return groupMembersStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupMembersStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupMembersStreamHash() => r'd11caab1246980234125bbfd3d6441054e22ca29';

final class GroupMembersStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<MemberItem>>, String> {
  GroupMembersStreamFamily._()
    : super(
        retry: null,
        name: r'groupMembersStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GroupMembersStreamProvider call(String groupId) =>
      GroupMembersStreamProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupMembersStreamProvider';
}

@ProviderFor(groupContributionsStream)
final groupContributionsStreamProvider = GroupContributionsStreamFamily._();

final class GroupContributionsStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ContributionItem>>,
          List<ContributionItem>,
          Stream<List<ContributionItem>>
        >
    with $FutureModifier<List<ContributionItem>>, $StreamProvider<List<ContributionItem>> {
  GroupContributionsStreamProvider._({
    required GroupContributionsStreamFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupContributionsStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupContributionsStreamHash();

  @override
  String toString() {
    return r'groupContributionsStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ContributionItem>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<ContributionItem>> create(Ref ref) {
    final argument = this.argument as String;
    return groupContributionsStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupContributionsStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupContributionsStreamHash() => r'14705b48d7c4439e27f3e07d1e1cd5e1ab548456';

final class GroupContributionsStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ContributionItem>>, String> {
  GroupContributionsStreamFamily._()
    : super(
        retry: null,
        name: r'groupContributionsStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GroupContributionsStreamProvider call(String groupId) =>
      GroupContributionsStreamProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupContributionsStreamProvider';
}

@ProviderFor(groupMeetingsStream)
final groupMeetingsStreamProvider = GroupMeetingsStreamFamily._();

final class GroupMeetingsStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MeetingItem>>,
          List<MeetingItem>,
          Stream<List<MeetingItem>>
        >
    with $FutureModifier<List<MeetingItem>>, $StreamProvider<List<MeetingItem>> {
  GroupMeetingsStreamProvider._({
    required GroupMeetingsStreamFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupMeetingsStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupMeetingsStreamHash();

  @override
  String toString() {
    return r'groupMeetingsStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<MeetingItem>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<MeetingItem>> create(Ref ref) {
    final argument = this.argument as String;
    return groupMeetingsStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupMeetingsStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupMeetingsStreamHash() => r'f23c746c63abd4daf68467f1d5239c46088dab88';

final class GroupMeetingsStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<MeetingItem>>, String> {
  GroupMeetingsStreamFamily._()
    : super(
        retry: null,
        name: r'groupMeetingsStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GroupMeetingsStreamProvider call(String groupId) =>
      GroupMeetingsStreamProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupMeetingsStreamProvider';
}

@ProviderFor(SyncController)
final syncControllerProvider = SyncControllerProvider._();

final class SyncControllerProvider extends $NotifierProvider<SyncController, SyncState> {
  SyncControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncControllerHash();

  @$internal
  @override
  SyncController create() => SyncController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<SyncState>(value));
  }
}

String _$syncControllerHash() => r'b422d388782c285e80b780773b3bb01e5989a94a';

abstract class _$SyncController extends $Notifier<SyncState> {
  SyncState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SyncState, SyncState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SyncState, SyncState>,
              SyncState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
