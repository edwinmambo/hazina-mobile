import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierCtrl = TextEditingController(text: 'chair@hazina.demo');
  final _passwordCtrl = TextEditingController(text: 'Hazina#2026');
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _inviteCtrl = TextEditingController();
  bool _registerMode = false;

  static const _demos = [
    ('Wanjiku · CHAIR', 'chair@hazina.demo'),
    ('Brian · Asst CHAIR', 'brian@hazina.demo'),
    ('Otieno · TREASURER', 'treasurer@hazina.demo'),
    ('Amina · SECRETARY', 'secretary@hazina.demo'),
    ('Kamau · MEMBER', 'kamau@hazina.demo'),
  ];

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _inviteCtrl.dispose();
    super.dispose();
  }

  Future<void> _openServerUrlDialog() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final current = resolveApiBaseUrl(prefs.getString(TokenStorageKeys.customApiUrl));
    final urlCtrl = TextEditingController(text: current);

    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return AlertDialog(
          title: const Text('API Server URL'),
          content: TextField(
            controller: urlCtrl,
            decoration: const InputDecoration(
              labelText: 'Hazina API Base URL',
              hintText: 'http://192.168.100.2:3000/api/v1',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await prefs.remove(TokenStorageKeys.customApiUrl);
                if (!dlgCtx.mounted) return;
                Navigator.of(dlgCtx).pop();
              },
              child: const Text('Reset Default'),
            ),
            FilledButton(
              onPressed: () async {
                final val = urlCtrl.text.trim();
                if (val.isNotEmpty) {
                  await prefs.setString(TokenStorageKeys.customApiUrl, val);
                }
                if (!dlgCtx.mounted) return;
                Navigator.of(dlgCtx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit() async {
    final notifier = ref.read(authControllerProvider.notifier);
    if (_registerMode) {
      await notifier.register(
        fullName: _nameCtrl.text,
        email: _identifierCtrl.text,
        phone: _phoneCtrl.text,
        password: _passwordCtrl.text,
        inviteCode: _inviteCtrl.text,
      );
    } else {
      await notifier.login(identifier: _identifierCtrl.text, password: _passwordCtrl.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                HazinaFadeSlide(
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'H',
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hazina',
                              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Chama, Merry-Go-Round & Group Savings',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Configure API Server URL',
                        onPressed: () => unawaited(_openServerUrlDialog()),
                        icon: const Icon(Icons.dns_outlined),
                      ),
                    ],
                  ),
                ),
                const Gap(24),
                HazinaFadeSlide(
                  index: 1,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _registerMode ? 'Create your Hazina account' : 'Sign in to your Chama',
                            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Gap(16),
                          if (auth.errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                auth.errorMessage!,
                                style: TextStyle(color: colorScheme.onErrorContainer, fontSize: 13),
                              ),
                            ),
                            const Gap(16),
                          ],
                          if (_registerMode) ...[
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(labelText: 'Full Name'),
                            ),
                            const Gap(12),
                            TextField(
                              controller: _phoneCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Kenyan M-Pesa Phone (07XXXXXXXX)',
                                helperText: 'If your Chair pre-added your phone, your Chama links automatically.',
                              ),
                            ),
                            const Gap(12),
                          ],
                          TextField(
                            controller: _identifierCtrl,
                            decoration: InputDecoration(
                              labelText: _registerMode ? 'Email Address' : 'Email or Kenyan Phone',
                            ),
                          ),
                          const Gap(12),
                          TextField(
                            controller: _passwordCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'Password'),
                          ),
                          if (_registerMode) ...[
                            const Gap(12),
                            TextField(
                              controller: _inviteCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Chama Invite Code (optional)',
                                hintText: 'Leave blank to start your own Chama',
                              ),
                            ),
                          ],
                          const Gap(18),
                          FilledButton(
                            onPressed: auth.isBusy ? null : () => unawaited(_submit()),
                            child: Text(
                              auth.isBusy
                                  ? 'Authenticating...'
                                  : (_registerMode ? 'Create Account' : 'Sign In'),
                            ),
                          ),
                          const Gap(8),
                          TextButton(
                            onPressed: () => setState(() => _registerMode = !_registerMode),
                            child: Text(
                              _registerMode
                                  ? 'Already have an account? Sign In'
                                  : 'New to Hazina? Create Account',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!_registerMode) ...[
                  const Gap(18),
                  HazinaFadeSlide(
                    index: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Demo Accounts:',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Gap(10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (label, email) in _demos)
                              ActionChip(
                                label: Text(label, style: const TextStyle(fontSize: 12)),
                                onPressed: auth.isBusy
                                    ? null
                                    : () {
                                        _identifierCtrl.text = email;
                                        _passwordCtrl.text = 'Hazina#2026';
                                        unawaited(_submit());
                                      },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
