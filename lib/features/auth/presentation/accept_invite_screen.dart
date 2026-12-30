import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Deep-link landing screen for `https://hazina.app/join/:code` and `hazina://join/:code`.
///
/// Differentiates:
/// 1. Already signed-in users -> confirms their identity, lets them pick preferred contact channel
///    (`WhatsApp` or `SMS`), and joins the Chama in 1 tap.
/// 2. New / unsigned users -> previews the Chama first, lets them pick preferred contact channel,
///    and either create a new account or sign in to accept the invitation.
class AcceptInviteScreen extends ConsumerStatefulWidget {
  const new({required this.inviteCode, super.key});

  final String inviteCode;

  @override
  ConsumerState<AcceptInviteScreen> createState() => _AcceptInviteScreenState();
}

class _AcceptInviteScreenState extends ConsumerState<AcceptInviteScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loadingPreview = true;
  bool _busy = false;
  bool _useExistingLogin = false;
  String _preferredChannel = 'WHATSAPP';
  Map<String, dynamic>? _preview;
  String? _previewError;

  @override
  void initState() {
    super.initState();
    final existingPref = ref.read(authControllerProvider).user?.preferredChannel;
    if (existingPref != null && existingPref.isNotEmpty) {
      _preferredChannel = existingPref;
    }
    unawaited(_loadPreview());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPreview() async {
    setState(() {
      _loadingPreview = true;
      _previewError = null;
    });
    try {
      final data = await ref.read(chamaSetupRepositoryProvider).previewInvite(widget.inviteCode);
      if (!mounted) return;
      setState(() {
        _preview = data;
        _loadingPreview = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _previewError = ChamaSetupRepository.extractError(
          e,
          'We could not find a Chama with invite code "${widget.inviteCode}".',
        );
        _loadingPreview = false;
      });
    }
  }

  Future<void> _confirmAndJoinSignedIn() async {
    setState(() => _busy = true);
    try {
      final authNotifier = ref.read(authControllerProvider.notifier);
      await authNotifier.updatePreferredChannel(_preferredChannel);
      final ok = await authNotifier.joinGroupByCode(widget.inviteCode);
      if (!mounted) return;
      if (ok) {
        unawaited(ref.read(syncControllerProvider.notifier).syncNow());
        HazinaIslandNotification.show(
          context,
          title: 'Joined ${_preview?['name'] ?? 'Chama'}!',
          subtitle: 'Notifications set to ${_preferredChannel == 'SMS' ? 'SMS' : 'WhatsApp'}',
        );
        context.go('/');
      } else {
        HazinaIslandNotification.show(
          context,
          title: 'Could not join Chama',
          subtitle: 'Check that the invite code is still valid',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitGuestAccept() async {
    final authNotifier = ref.read(authControllerProvider.notifier);
    setState(() => _busy = true);
    try {
      if (_useExistingLogin) {
        final ok = await authNotifier.login(
          identifier: _emailCtrl.text.trim().isNotEmpty
              ? _emailCtrl.text.trim()
              : _phoneCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
        if (!mounted) return;
        if (!ok) {
          HazinaIslandNotification.show(
            context,
            title: ref.read(authControllerProvider).errorMessage ?? 'Sign in failed',
            isError: true,
          );
          return;
        }
        await authNotifier.updatePreferredChannel(_preferredChannel);
        await authNotifier.joinGroupByCode(widget.inviteCode);
        if (!mounted) return;
        unawaited(ref.read(syncControllerProvider.notifier).syncNow());
        HazinaIslandNotification.show(
          context,
          title: 'Signed in & joined ${_preview?['name'] ?? 'Chama'}!',
        );
        context.go('/');
      } else {
        final fullName = _nameCtrl.text.trim();
        final email = _emailCtrl.text.trim();
        final phone = _phoneCtrl.text.trim();
        final password = _passwordCtrl.text;
        if (fullName.length < 2 || email.isEmpty || phone.length < 9 || password.length < 8) {
          HazinaIslandNotification.show(
            context,
            title: 'Fill in your name, Kenyan phone, email & password (8+ chars)',
            isError: true,
          );
          return;
        }
        final ok = await authNotifier.register(
          fullName: fullName,
          email: email,
          phone: phone,
          password: password,
          inviteCode: widget.inviteCode,
          preferredChannel: _preferredChannel,
        );
        if (!mounted) return;
        if (ok) {
          unawaited(ref.read(syncControllerProvider.notifier).syncNow());
          HazinaIslandNotification.show(
            context,
            title: 'Welcome to ${_preview?['name'] ?? 'your Chama'}!',
            subtitle: 'Reminders will use ${_preferredChannel == 'SMS' ? 'SMS' : 'WhatsApp'}',
          );
          context.go('/');
        } else {
          HazinaIslandNotification.show(
            context,
            title: ref.read(authControllerProvider).errorMessage ?? 'Could not create account',
            isError: true,
          );
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chama Invitation'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go(auth.isAuthenticated ? '/' : '/login'),
        ),
      ),
      body: SafeArea(
        child: _loadingPreview
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
                children: [
                  // Chama Invite Preview Banner
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const HazinaLogoMark(size: 46),
                              const Gap(12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _preview?['name']?.toString() ?? 'Chama Invite',
                                      style: textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'Invite Code: ${widget.inviteCode.toUpperCase()}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_previewError != null) ...[
                            const Gap(12),
                            Text(
                              _previewError!,
                              style: TextStyle(
                                color: colorScheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ] else if (_preview != null) ...[
                            if ((_preview!['description']?.toString() ?? '').isNotEmpty) ...[
                              const Gap(10),
                              Text(
                                _preview!['description'].toString(),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const Gap(12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Chip(
                                  avatar: const Icon(Icons.groups_rounded, size: 16),
                                  label: Text('${_preview!['memberCount'] ?? 1} members'),
                                ),
                                Chip(
                                  avatar: const Icon(
                                    Icons.account_balance_wallet_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _preview!['enableLoans'] == true
                                        ? 'Savings & Loans'
                                        : 'Savings & Merry-Go-Round',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const Gap(18),

                  // Preferred Contact Channel Selector (WhatsApp vs SMS)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preferred Communication Channel',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Gap(4),
                          Text(
                            'Choose how you prefer to receive Chama reminders, payout turns, and meeting updates.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Gap(14),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(
                                  value: 'WHATSAPP',
                                  icon: Icon(Icons.chat_rounded, size: 18),
                                  label: Text('WhatsApp'),
                                ),
                                ButtonSegment(
                                  value: 'SMS',
                                  icon: Icon(Icons.sms_outlined, size: 18),
                                  label: Text('SMS'),
                                ),
                              ],
                              selected: {_preferredChannel},
                              onSelectionChanged: (sel) {
                                setState(() => _preferredChannel = sel.first);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Gap(18),

                  if (auth.isAuthenticated) ...[
                    // Signed-In Confirmation Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Confirm Your Identity',
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const Gap(6),
                            Text(
                              'Signed in as ${auth.user!.fullName} (${auth.user!.phone}).',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const Gap(18),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: FilledButton.icon(
                                onPressed: (_busy || _previewError != null)
                                    ? null
                                    : () => unawaited(_confirmAndJoinSignedIn()),
                                icon: const Icon(Icons.verified_user_outlined),
                                label: Text(_busy ? 'Joining Chama...' : 'Confirm & Accept Invite'),
                              ),
                            ),
                            const Gap(10),
                            Center(
                              child: TextButton(
                                onPressed: () =>
                                    unawaited(ref.read(authControllerProvider.notifier).logout()),
                                child: const Text('Not you? Sign out & use another account'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    // Guest Register OR Sign In to Accept Invite
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(value: false, label: Text('New Member')),
                                  ButtonSegment(value: true, label: Text('Already Have Account')),
                                ],
                                selected: {_useExistingLogin},
                                onSelectionChanged: (sel) =>
                                    setState(() => _useExistingLogin = sel.first),
                              ),
                            ),
                            const Gap(16),
                            if (!_useExistingLogin) ...[
                              TextField(
                                controller: _nameCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  hintText: 'e.g. Grace Wanjiku',
                                ),
                              ),
                              const Gap(12),
                              TextField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.call_outlined),
                                  labelText: 'Kenyan Phone Number',
                                  hintText: '0712 345 678',
                                ),
                              ),
                              const Gap(12),
                              TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email Address',
                                  hintText: 'name@example.com',
                                ),
                              ),
                            ] else ...[
                              TextField(
                                controller: _emailCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Email or Phone Number',
                                  hintText: '0712 345 678 or email',
                                ),
                              ),
                            ],
                            const Gap(12),
                            TextField(
                              controller: _passwordCtrl,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: _useExistingLogin
                                    ? 'Password'
                                    : 'Create Password (min 8 chars)',
                              ),
                            ),
                            const Gap(18),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: FilledButton.icon(
                                onPressed: (_busy || _previewError != null)
                                    ? null
                                    : () => unawaited(_submitGuestAccept()),
                                icon: const Icon(Icons.group_add_rounded),
                                label: Text(
                                  _busy
                                      ? 'Accepting Invite...'
                                      : (_useExistingLogin
                                            ? 'Sign In & Join Chama'
                                            : 'Create Account & Join'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
