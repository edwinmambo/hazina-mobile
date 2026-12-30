import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Secretary-optimized Meetings & Minutes screen:
/// - 1-Step Meeting Creation WITH inline member attendance selection (`Present` / `Late` / `Excused` / `Absent`)
/// - Zero noisy "Synced" badges on meeting notes
/// - Secretary-only 1-Tap "Copy WhatsApp Minutes" formatter
class MeetingsScreen extends ConsumerWidget {
  const new({super.key});

  static const _statuses = ['PRESENT', 'LATE', 'EXCUSED', 'ABSENT'];

  String _formatMeetingWhatsapp(String groupName, MeetingItem mt) {
    final dateStr = mt.scheduledAt.toIso8601String().substring(0, 10);
    final decoded = (jsonDecode(mt.attendancesJson) as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();

    final present = <String>[];
    final lateList = <String>[];
    final excused = <String>[];
    final absent = <String>[];

    for (final row in decoded) {
      final firstName = (row['fullName']?.toString() ?? 'Member').split(' ').first;
      switch (row['status']?.toString().toUpperCase()) {
        case 'LATE':
          lateList.add(firstName);
        case 'EXCUSED':
          excused.add(firstName);
        case 'ABSENT':
          absent.add(firstName);
        default:
          present.add(firstName);
      }
    }

    final lines = <String>[
      '*$groupName · ${mt.title}*',
      'Date: $dateStr${mt.location != null && mt.location!.isNotEmpty ? ' · ${mt.location}' : ''}',
      'Present (${present.length}): ${present.isEmpty ? 'None' : present.join(', ')}',
      if (lateList.isNotEmpty) 'Late (${lateList.length}): ${lateList.join(', ')}',
      if (excused.isNotEmpty) 'Excused (${excused.length}): ${excused.join(', ')}',
      if (absent.isNotEmpty) 'Absent (${absent.length}): ${absent.join(', ')}',
      if ((mt.minutes ?? '').trim().isNotEmpty) ...['', '*Secretary Minutes:*', mt.minutes!.trim()],
    ];
    return lines.join('\n');
  }

  Future<void> _copyMinutesToWhatsapp(
    BuildContext context,
    String groupName,
    MeetingItem mt,
  ) async {
    final text = _formatMeetingWhatsapp(groupName, mt);
    final opened = await HazinaExternalLauncher.openWhatsApp(message: text);
    if (!context.mounted) return;
    HazinaIslandNotification.show(
      context,
      title: opened ? 'Opening WhatsApp...' : 'WhatsApp meeting minutes copied!',
      subtitle: 'Pick your Chama group in WhatsApp to share',
      icon: Icons.chat_rounded,
    );
  }

  Future<void> _openCreateMeetingSheet(
    BuildContext context,
    WidgetRef ref,
    MobileMembership active,
    List<MemberItem> members,
  ) async {
    final titleCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final minCtrl = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    // Inline attendance rows initialized to PRESENT so Secretary marks attendance in 1 step!
    final attendances = members
        .map(
          (m) => <String, dynamic>{
            'membershipId': m.id,
            'fullName': m.fullName,
            'status': 'PRESENT',
            'notes': null,
          },
        )
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomPad =
                MediaQuery.viewInsetsOf(sheetCtx).bottom +
                MediaQuery.paddingOf(sheetCtx).bottom +
                28;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.88,
              maxChildSize: 0.96,
              minChildSize: 0.6,
              builder: (_, scrollCtrl) {
                return ListView(
                  controller: scrollCtrl,
                  padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
                  children: [
                    Text(
                      'New Chama Meeting',
                      style: Theme.of(ctx).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Gap(4),
                    Text(
                      'Record details, member attendance, and minutes together in one step.',
                      style: Theme.of(ctx).textTheme.bodySmall
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const Gap(16),
                    TextField(
                      controller: titleCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Meeting Title',
                        hintText: 'e.g. Monthly General Sitting',
                      ),
                    ),
                    const Gap(12),
                    TextField(
                      controller: locCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Location (optional)',
                        hintText: 'e.g. Residence / Google Meet',
                      ),
                    ),
                    const Gap(12),
                    TextField(
                      controller: minCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Meeting Notes & Resolutions',
                        hintText: 'Key decisions, contributions discussed, next host...',
                      ),
                    ),
                    if (attendances.isNotEmpty) ...[
                      const Gap(20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Member Attendance (${attendances.length})',
                            style: Theme.of(ctx).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Tap status to toggle',
                            style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const Gap(10),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var i = 0; i < attendances.length; i++) ...[
                              if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
                              _AttendanceSelectorRow(
                                row: attendances[i],
                                canEdit: true,
                                onStatusChanged: (next) {
                                  setSheetState(() => attendances[i]['status'] = next);
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const Gap(22),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton.icon(
                        onPressed: () async {
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) {
                            HazinaIslandNotification.show(
                              context,
                              title: 'Enter a meeting title first',
                              isError: true,
                            );
                            return;
                          }
                          await ref
                              .read(syncControllerProvider.notifier)
                              .createOfflineMeeting(
                                groupId: active.groupId,
                                title: title,
                                location: locCtrl.text.trim(),
                                minutes: minCtrl.text.trim(),
                                members: members,
                                initialAttendances: attendances,
                              );
                          if (!sheetCtx.mounted) return;
                          Navigator.of(sheetCtx).pop();
                          if (!context.mounted) return;
                          final presentCount = attendances
                              .where((a) => a['status'] == 'PRESENT' || a['status'] == 'LATE')
                              .length;
                          HazinaIslandNotification.show(
                            context,
                            title: 'Meeting & attendance saved!',
                            subtitle: '$presentCount/${attendances.length} marked present',
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Save Meeting & Attendance'),
                      ),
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

  Future<void> _openAttendanceSheet(
    BuildContext context,
    WidgetRef ref,
    MobileMembership active,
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
    final colorScheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomPad =
                MediaQuery.viewInsetsOf(sheetCtx).bottom +
                MediaQuery.paddingOf(sheetCtx).bottom +
                28;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85,
              maxChildSize: 0.96,
              builder: (_, scrollCtrl) {
                return ListView(
                  controller: scrollCtrl,
                  padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            meeting.title,
                            style: Theme.of(ctx).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        // Secretary-only WhatsApp share for meeting minutes
                        if (active.isSecretary)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                            onPressed: () => unawaited(
                              _copyMinutesToWhatsapp(
                                context,
                                active.groupName,
                                MeetingItem(
                                  id: meeting.id,
                                  groupId: meeting.groupId,
                                  title: meeting.title,
                                  scheduledAt: meeting.scheduledAt,
                                  location: meeting.location,
                                  minutes: minutesCtrl.text,
                                  attendancesJson: jsonEncode(decoded),
                                  syncStatus: meeting.syncStatus,
                                  idempotencyKey: meeting.idempotencyKey,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.share_rounded, size: 15),
                            label: const Text('Copy WhatsApp'),
                          ),
                      ],
                    ),
                    const Gap(14),
                    TextField(
                      controller: minutesCtrl,
                      enabled: canEdit,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: canEdit
                            ? 'Secretary Meeting Minutes'
                            : 'Meeting Minutes (Read-Only)',
                      ),
                    ),
                    const Gap(18),
                    Text(
                      'Attendance (${decoded.length})',
                      style: Theme.of(ctx).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Gap(10),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < decoded.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
                            _AttendanceSelectorRow(
                              row: decoded[i],
                              canEdit: canEdit,
                              onStatusChanged: (next) {
                                setSheetState(() => decoded[i]['status'] = next);
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (canEdit) ...[
                      const Gap(20),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton.icon(
                          onPressed: () async {
                            await ref
                                .read(syncControllerProvider.notifier)
                                .saveOfflineMeetingAttendance(
                                  meeting: meeting,
                                  minutes: minutesCtrl.text.trim(),
                                  attendances: decoded,
                                );
                            if (!sheetCtx.mounted) return;
                            Navigator.of(sheetCtx).pop();
                            if (!context.mounted) return;
                            HazinaIslandNotification.show(
                              context,
                              title: 'Minutes & attendance updated!',
                            );
                          },
                          icon: const Icon(Icons.save_rounded),
                          label: const Text('Save Attendance & Minutes'),
                        ),
                      ),
                    ],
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    if (active == null) {
      return const Center(child: Text('Select a Chama first.'));
    }

    final meetings = ref.watch(groupMeetingsStreamProvider(active.groupId)).value ?? const [];
    final members = ref.watch(groupMembersStreamProvider(active.groupId)).value ?? const [];
    final canRecordMeetings = active.isSecretary || (active.isChair && members.length <= 1);

    return Scaffold(
      body: meetings.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.event_note_outlined, size: 44, color: colorScheme.onSurfaceVariant),
                    const Gap(12),
                    Text(
                      'No meetings recorded yet',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Gap(4),
                    Text(
                      canRecordMeetings
                          ? 'Tap New Meeting below to take roll call and record minutes.'
                          : 'Your Chama Secretary will publish meeting attendance and minutes here.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.fromLTRB(18, 18, 18, bottomSafe + 90),
              itemCount: meetings.length,
              itemBuilder: (context, index) {
                final mt = meetings[index];
                final dateStr = mt.scheduledAt.toIso8601String().substring(0, 10);
                final att = (jsonDecode(mt.attendancesJson) as List<dynamic>)
                    .whereType<Map<String, dynamic>>()
                    .toList();
                final presentCount = att
                    .where((a) => a['status'] == 'PRESENT' || a['status'] == 'LATE')
                    .length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HazinaFadeSlide(
                    index: index.clamp(0, 5),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => unawaited(
                          _openAttendanceSheet(
                            context,
                            ref,
                            active,
                            mt,
                            members,
                            canRecordMeetings,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      mt.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (mt.syncStatus != 'synced')
                                    Text(
                                      'Sending...',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.primary,
                                      ),
                                    )
                                  else if (att.isNotEmpty)
                                    Text(
                                      '$presentCount/${att.length} present',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                ],
                              ),
                              const Gap(4),
                              Text(
                                '$dateStr${mt.location != null && mt.location!.isNotEmpty ? ' · ${mt.location}' : ''}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if ((mt.minutes ?? '').trim().isNotEmpty) ...[
                                const Gap(8),
                                Text(
                                  mt.minutes!.trim(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13.5),
                                ),
                              ],
                              if (active.isSecretary) ...[
                                const Gap(12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () => unawaited(
                                      _copyMinutesToWhatsapp(context, active.groupName, mt),
                                    ),
                                    icon: const Icon(Icons.share_rounded, size: 15),
                                    label: const Text('Share WhatsApp Minutes'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: canRecordMeetings
          ? Padding(
              padding: EdgeInsets.only(bottom: bottomSafe > 0 ? 4 : 0),
              child: FloatingActionButton.extended(
                onPressed: () => unawaited(_openCreateMeetingSheet(context, ref, active, members)),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New Meeting', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            )
          : null,
    );
  }
}

class _AttendanceSelectorRow extends StatelessWidget {
  const new({required this.row, required this.canEdit, required this.onStatusChanged});

  final Map<String, dynamic> row;
  final bool canEdit;
  final ValueChanged<String> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = (row['status']?.toString() ?? 'PRESENT').toUpperCase();

    final mappedForColor = switch (current) {
      'PRESENT' => 'PAID',
      'LATE' || 'EXCUSED' => 'PARTIAL',
      _ => 'PENDING',
    };
    final (pillBg, pillFg, _) = AppTheme.statusColors(mappedForColor, theme.brightness);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  row['fullName']?.toString() ?? 'Member',
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
              ),
              if (!canEdit)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    current,
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: pillFg),
                  ),
                ),
            ],
          ),
          if (canEdit) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final st in MeetingsScreen._statuses)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(switch (st) {
                      'PRESENT' => 'Present',
                      'LATE' => 'Late',
                      'EXCUSED' => 'Excused',
                      _ => 'Absent',
                    }, style: const TextStyle(fontSize: 11.5)),
                    selected: current == st,
                    onSelected: (_) => onStatusChanged(st),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
