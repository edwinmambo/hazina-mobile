import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/shared/widgets/sync_status_badge.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _openCreateMeetingDialog(
    BuildContext context,
    WidgetRef ref,
    String groupId,
    List<MemberItem> members,
  ) async {
    final titleCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final minCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return AlertDialog(
          title: const Text('New Chama Meeting (Offline-Ready)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Meeting Title',
                    hintText: 'January Monthly Sitting',
                  ),
                ),
                const Gap(10),
                TextField(
                  controller: locCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'Family Residence / Google Meet',
                  ),
                ),
                const Gap(10),
                TextField(
                  controller: minCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Initial Minutes / Notes'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dlgCtx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                await ref
                    .read(syncControllerProvider.notifier)
                    .createOfflineMeeting(
                      groupId: groupId,
                      title: titleCtrl.text.trim(),
                      location: locCtrl.text.trim(),
                      minutes: minCtrl.text.trim(),
                      members: members,
                    );
                if (!dlgCtx.mounted) return;
                Navigator.of(dlgCtx).pop();
              },
              child: const Text('Save Meeting'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openAttendanceSheet(
    BuildContext context,
    WidgetRef ref,
    MeetingItem meeting,
    List<MemberItem> cachedMembers,
    bool canEdit,
  ) async {
    final decoded = (jsonDecode(meeting.attendancesJson) as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(Map<String, dynamic>.from)
        .toList();

    if (decoded.isEmpty && cachedMembers.isNotEmpty) {
      for (final m in cachedMembers) {
        decoded.add({'membershipId': m.id, 'fullName': m.fullName, 'status': 'PRESENT'});
      }
    }

    final minutesCtrl = TextEditingController(text: meeting.minutes ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.82,
              maxChildSize: 0.95,
              builder: (_, scrollCtrl) {
                return ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            meeting.title,
                            style: Theme.of(ctx).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        SyncStatusBadge(status: meeting.syncStatus),
                      ],
                    ),
                    const Gap(14),
                    TextField(
                      controller: minutesCtrl,
                      enabled: canEdit,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: canEdit
                            ? 'Secretary Meeting Minutes (Offline-Synced)'
                            : 'Secretary Meeting Minutes (Read-Only)',
                      ),
                    ),
                    const Gap(16),
                    Text(
                      'Attendance Checklist',
                      style: Theme.of(ctx).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Gap(8),
                    for (final row in decoded)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                row['fullName']?.toString() ?? 'Member',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            DropdownButton<String>(
                              value: row['status']?.toString() ?? 'PRESENT',
                              items: const [
                                DropdownMenuItem(value: 'PRESENT', child: Text('PRESENT')),
                                DropdownMenuItem(value: 'LATE', child: Text('LATE')),
                                DropdownMenuItem(value: 'EXCUSED', child: Text('EXCUSED')),
                                DropdownMenuItem(value: 'ABSENT', child: Text('ABSENT')),
                              ],
                              onChanged: !canEdit
                                  ? null
                                  : (nextStatus) {
                                      if (nextStatus == null) return;
                                      setSheetState(() => row['status'] = nextStatus);
                                    },
                            ),
                          ],
                        ),
                      ),
                    const Gap(16),
                    if (canEdit)
                      FilledButton.icon(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await ref
                              .read(syncControllerProvider.notifier)
                              .saveOfflineMeetingAttendance(
                                meeting: meeting,
                                minutes: minutesCtrl.text.trim(),
                                attendances: decoded,
                              );
                          if (!sheetCtx.mounted) return;
                          Navigator.of(sheetCtx).pop();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Attendance & minutes saved to offline sync queue!'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save Attendance & Minutes'),
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    if (active == null) {
      return const Center(child: Text('Select a Chama first.'));
    }

    final meetings = ref.watch(groupMeetingsStreamProvider(active.groupId)).value ?? const [];
    final members = ref.watch(groupMembersStreamProvider(active.groupId)).value ?? const [];

    // Strict Secretary segregation (with solo-founder Chair fallback when no Secretary appointed yet)
    final canRecordMeetings = active.isSecretary || (active.isChair && members.length <= 1);

    return Scaffold(
      body: meetings.isEmpty
          ? const Center(child: Text('No meetings recorded yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: meetings.length,
              itemBuilder: (context, index) {
                final mt = meetings[index];
                final dateStr = mt.scheduledAt.toIso8601String().substring(0, 10);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      onTap: () => unawaited(
                        _openAttendanceSheet(context, ref, mt, members, canRecordMeetings),
                      ),
                      title: Text(mt.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '$dateStr${mt.location != null ? ' · ${mt.location}' : ''}\n'
                        '${mt.minutes ?? 'Tap to view attendance & minutes'}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: SyncStatusBadge(status: mt.syncStatus),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: canRecordMeetings
          ? FloatingActionButton.extended(
              onPressed: () =>
                  unawaited(_openCreateMeetingDialog(context, ref, active.groupId, members)),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Meeting'),
            )
          : null,
    );
  }
}
