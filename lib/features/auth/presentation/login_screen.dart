import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

enum _AuthViewMode { welcome, signIn, signUp }

/// Modern consumer-grade Auth experience:
/// 1. Clean Welcome Action Hub: "Continue with Google", "Create Free Account", "Sign In"
/// 2. Focused Sign In & Sign Up flows with blank inputs (zero pre-filled demo clutter!)
/// 3. Discreet collapsible "Try Demo Accounts" drawer + Server Connection tester for hotspot/LAN dev
class LoginScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _inviteCtrl = TextEditingController();

  _AuthViewMode _mode = _AuthViewMode.welcome;
  bool _obscurePassword = true;
  bool _showDemos = false;
  bool _googleBusy = false;
  String _preferredChannel = 'WHATSAPP';

  static const List<(String, String, IconData)> _demos = [
    ('Wanjiku · CHAIR', 'chair@hazina.demo', Icons.verified_user_outlined),
    ('Brian · Asst CHAIR', 'brian@hazina.demo', Icons.shield_outlined),
    ('Otieno · TREASURER', 'treasurer@hazina.demo', Icons.account_balance_wallet_outlined),
    ('Amina · SECRETARY', 'secretary@hazina.demo', Icons.edit_note_rounded),
    ('Kamau · MEMBER', 'kamau@hazina.demo', Icons.person_outline_rounded),
  ];

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _inviteCtrl.dispose();
    super.dispose();
  }

  void _switchMode(_AuthViewMode next) {
    setState(() => _mode = next);
  }

  Future<void> _openServerUrlDialog() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final current = resolveApiBaseUrl(prefs.getString(TokenStorageKeys.customApiUrl));
    final urlCtrl = TextEditingController(text: current);
    String? testResult;
    var testing = false;

    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) => AlertDialog(
            title: const Text('Hazina API Server'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Point this phone to your computer IP on Wi-Fi or mobile hotspot.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const Gap(12),
                TextField(
                  controller: urlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'API Base URL',
                    hintText: 'http://10.34.163.164:3000/api/v1',
                  ),
                ),
                if (testResult != null) ...[
                  const Gap(10),
                  Text(
                    testResult!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: testResult!.startsWith('Connected')
                          ? Theme.of(ctx).colorScheme.primary
                          : Theme.of(ctx).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: testing
                    ? null
                    : () async {
                        setDlgState(() {
                          testing = true;
                          testResult = null;
                        });
                        final base = urlCtrl.text.trim().replaceAll(RegExp(r'/+$'), '');
                        try {
                          final probe = Dio(
                            BaseOptions(
                              connectTimeout: const Duration(seconds: 4),
                              receiveTimeout: const Duration(seconds: 4),
                            ),
                          );
                          final res = await probe.get<dynamic>('$base/health');
                          setDlgState(() {
                            testing = false;
                            testResult = res.statusCode == 200
                                ? 'Connected! Server is reachable.'
                                : 'Server replied with HTTP ${res.statusCode}';
                          });
                        } on Object {
                          setDlgState(() {
                            testing = false;
                            testResult =
                                'Could not reach $base/health. Check hotspot IP & Windows Firewall port 3000.';
                          });
                        }
                      },
                child: Text(testing ? 'Testing...' : 'Test'),
              ),
              TextButton(
                onPressed: () async {
                  await prefs.remove(TokenStorageKeys.customApiUrl);
                  ref.invalidate(dioClientProvider);
                  if (!dlgCtx.mounted) return;
                  Navigator.of(dlgCtx).pop();
                },
                child: const Text('Reset'),
              ),
              FilledButton(
                onPressed: () async {
                  final val = urlCtrl.text.trim();
                  if (val.isNotEmpty) {
                    await prefs.setString(TokenStorageKeys.customApiUrl, val);
                    ref.invalidate(dioClientProvider);
                  }
                  if (!dlgCtx.mounted) return;
                  Navigator.of(dlgCtx).pop();
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  static const _googleWebClientId =
      '1062029097466-ut3q1r94nr86b3b962mbj1bo7a8lul32.apps.googleusercontent.com';

  Future<void> _handleGoogleSignIn() async {
    setState(() => _googleBusy = true);
    try {
      final googleSignIn = GoogleSignIn(
        serverClientId: _googleWebClientId,
        scopes: ['email', 'profile'],
      );
      final account = await googleSignIn.signIn();
      if (!mounted) return;
      if (account == null) {
        setState(() => _googleBusy = false);
        return;
      }
      final googleAuth = await account.authentication;
      if (!mounted) return;
      final ok = await ref
          .read(authControllerProvider.notifier)
          .signInWithGoogle(
            idToken: googleAuth.idToken,
            email: account.email,
            fullName: account.displayName,
            inviteCode: _inviteCtrl.text.trim().isEmpty ? null : _inviteCtrl.text.trim(),
          );
      if (!mounted) return;
      if (!ok) {
        HazinaIslandNotification.show(
          context,
          title: ref.read(authControllerProvider).errorMessage ?? 'Google sign-in failed',
          isError: true,
        );
      }
    } on PlatformException {
      if (!mounted) return;
      // Android Google OAuth SHA-1 not yet registered in Google Cloud Console (ApiException: 10)
      // Offer clean local dev Google email fallback so testing is never blocked!
      setState(() => _googleBusy = false);
      await _openGoogleLocalFallbackDialog();
      return;
    } on Object {
      if (!mounted) return;
      setState(() => _googleBusy = false);
      await _openGoogleLocalFallbackDialog();
      return;
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  Future<void> _openGoogleLocalFallbackDialog() async {
    final gEmailCtrl = TextEditingController();
    final gNameCtrl = TextEditingController();
    final gPhoneCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad =
            MediaQuery.viewInsetsOf(sheetCtx).bottom + MediaQuery.paddingOf(sheetCtx).bottom + 24;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 6, 22, bottomPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _GoogleGMark(size: 24),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      'Continue with Google Account',
                      style: Theme.of(sheetCtx).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const Gap(6),
              Text(
                'Native Google OAuth needs your Android SHA-1 added in Google Cloud Console. '
                'For local testing, enter your Google email below to sign in instantly:',
                style: Theme.of(sheetCtx).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(sheetCtx).colorScheme.onSurfaceVariant),
              ),
              const Gap(14),
              TextField(
                controller: gEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Google Email Address',
                  hintText: 'you@gmail.com',
                ),
              ),
              const Gap(10),
              TextField(
                controller: gNameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full Name (optional)',
                  hintText: 'e.g. Edwin Mambo',
                ),
              ),
              const Gap(10),
              TextField(
                controller: gPhoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Kenyan M-Pesa Phone (optional)',
                  hintText: '0712 345 678',
                ),
              ),
              const Gap(18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () async {
                    final email = gEmailCtrl.text.trim();
                    if (!email.contains('@')) {
                      HazinaIslandNotification.show(
                        context,
                        title: 'Enter a valid Google email address',
                        isError: true,
                      );
                      return;
                    }
                    Navigator.of(sheetCtx).pop();
                    final ok = await ref
                        .read(authControllerProvider.notifier)
                        .signInWithGoogle(
                          email: email,
                          fullName: gNameCtrl.text.trim().isEmpty ? null : gNameCtrl.text.trim(),
                          phone: gPhoneCtrl.text.trim().isEmpty ? null : gPhoneCtrl.text.trim(),
                        );
                    if (!mounted) return;
                    if (!ok) {
                      HazinaIslandNotification.show(
                        context,
                        title: ref.read(authControllerProvider).errorMessage ?? 'Sign in failed',
                        isError: true,
                      );
                    }
                  },
                  child: const Text('Continue with Google'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitSignIn() async {
    final id = _identifierCtrl.text.trim();
    final pw = _passwordCtrl.text;
    if (id.isEmpty || pw.isEmpty) {
      HazinaIslandNotification.show(
        context,
        title: 'Enter your email/phone and password',
        isError: true,
      );
      return;
    }
    await ref.read(authControllerProvider.notifier).login(identifier: id, password: pw);
  }

  Future<void> _submitSignUp() async {
    final fullName = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pw = _passwordCtrl.text;
    if (fullName.length < 2 ||
        phone.replaceAll(RegExp(r'\D'), '').length < 9 ||
        !email.contains('@')) {
      HazinaIslandNotification.show(
        context,
        title: 'Enter your full name, valid Kenyan phone, and email',
        isError: true,
      );
      return;
    }
    if (pw.length < 8) {
      HazinaIslandNotification.show(
        context,
        title: 'Password must be at least 8 characters',
        isError: true,
      );
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: fullName,
          email: email,
          phone: phone,
          password: pw,
          inviteCode: _inviteCtrl.text.trim().isEmpty ? null : _inviteCtrl.text.trim(),
          preferredChannel: _preferredChannel,
        );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final activeUrl = resolveApiBaseUrl(prefs.getString(TokenStorageKeys.customApiUrl));
    final hostLabel = Uri.tryParse(activeUrl)?.host ?? 'server';
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final busy = auth.isBusy || _googleBusy;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
              children: [
                // Top Row: Back button (when inside Sign In / Sign Up) + Server URL pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_mode != _AuthViewMode.welcome)
                      IconButton.filledTonal(
                        onPressed: busy ? null : () => _switchMode(_AuthViewMode.welcome),
                        icon: const Icon(Icons.arrow_back_rounded),
                      )
                    else
                      const SizedBox(width: 40),
                    ActionChip(
                      avatar: Icon(Icons.dns_outlined, size: 15, color: colorScheme.primary),
                      label: Text(
                        hostLabel,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => unawaited(_openServerUrlDialog()),
                    ),
                  ],
                ),
                const Gap(18),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  child: switch (_mode) {
                    _AuthViewMode.welcome => _buildWelcomeHub(
                      context,
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      auth: auth,
                      busy: busy,
                    ),
                    _AuthViewMode.signIn => _buildSignInForm(
                      context,
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      auth: auth,
                      busy: busy,
                    ),
                    _AuthViewMode.signUp => _buildSignUpForm(
                      context,
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      auth: auth,
                      busy: busy,
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHub(
    BuildContext context, {
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AuthSessionState auth,
    required bool busy,
  }) {
    return Column(
      key: const ValueKey('welcome'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap(14),
        const Center(child: HazinaLogoMark(size: 72)),
        const Gap(20),
        Text(
          'Hazina',
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const Gap(6),
        Text(
          'Transparent Chama, Merry-Go-Round & Group Savings — built for trust.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const Gap(36),

        // 1. Continue with Google (Famous Primary Social Auth CTA)
        _GoogleActionButton(
          busy: _googleBusy,
          onPressed: busy ? null : () => unawaited(_handleGoogleSignIn()),
        ),
        const Gap(16),

        // Clean "or" divider
        Row(
          children: [
            Expanded(child: Divider(color: colorScheme.outlineVariant)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'or',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(child: Divider(color: colorScheme.outlineVariant)),
          ],
        ),
        const Gap(16),

        // 2. Primary Create Account Action Button
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: busy ? null : () => _switchMode(_AuthViewMode.signUp),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
            label: const Text('Create Free Account'),
          ),
        ),
        const Gap(12),

        // 3. Secondary Sign In Action Button
        SizedBox(
          height: 54,
          child: OutlinedButton.icon(
            onPressed: busy ? null : () => _switchMode(_AuthViewMode.signIn),
            icon: const Icon(Icons.login_rounded, size: 20),
            label: const Text('Sign In with Email or Phone'),
          ),
        ),
        const Gap(28),

        // Discreet collapsible Quick Demo Accounts (clean & out of the way for real users!)
        Center(
          child: TextButton.icon(
            onPressed: () => setState(() => _showDemos = !_showDemos),
            icon: Icon(_showDemos ? Icons.expand_less_rounded : Icons.bolt_rounded, size: 18),
            label: Text(
              _showDemos ? 'Hide Demo Accounts' : 'Quick Demo Accounts',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: _showDemos
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (label, email, icon) in _demos)
                        Material(
                          color: colorScheme.surfaceContainerLowest,
                          shape: StadiumBorder(
                            side: BorderSide(color: colorScheme.outline, width: 1.1),
                          ),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: busy
                                ? null
                                : () => unawaited(
                                    ref
                                        .read(authControllerProvider.notifier)
                                        .login(identifier: email, password: 'Hazina#2026'),
                                  ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(icon, size: 16, color: colorScheme.primary),
                                  const SizedBox(width: 6),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildSignInForm(
    BuildContext context, {
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AuthSessionState auth,
    required bool busy,
  }) {
    return HazinaFadeSlide(
      key: const ValueKey('signIn'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sign in to your Chama',
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const Gap(6),
          Text(
            'Use your email address or Kenyan M-Pesa phone number.',
            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const Gap(20),
          if (auth.errorMessage != null) ...[
            _ErrorBanner(message: auth.errorMessage!),
            const Gap(16),
          ],
          TextField(
            controller: _identifierCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
              labelText: 'Email or Kenyan Phone',
              hintText: '0712 345 678 or you@email.com',
            ),
          ),
          const Gap(14),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              labelText: 'Password',
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const Gap(22),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: busy ? null : () => unawaited(_submitSignIn()),
              child: Text(auth.isBusy ? 'Signing In...' : 'Sign In'),
            ),
          ),
          const Gap(14),
          _GoogleActionButton(
            busy: _googleBusy,
            onPressed: busy ? null : () => unawaited(_handleGoogleSignIn()),
          ),
          const Gap(16),
          TextButton(
            onPressed: busy ? null : () => _switchMode(_AuthViewMode.signUp),
            child: const Text(
              'New to Hazina? Create Free Account',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm(
    BuildContext context, {
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AuthSessionState auth,
    required bool busy,
  }) {
    return HazinaFadeSlide(
      key: const ValueKey('signUp'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Create your Hazina account',
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const Gap(6),
          Text(
            'Start your own Chama or auto-link if your Chair already added your phone.',
            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const Gap(18),
          if (auth.errorMessage != null) ...[
            _ErrorBanner(message: auth.errorMessage!),
            const Gap(16),
          ],
          _GoogleActionButton(
            label: 'Sign up with Google',
            busy: _googleBusy,
            onPressed: busy ? null : () => unawaited(_handleGoogleSignIn()),
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(child: Divider(color: colorScheme.outlineVariant)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'or with phone & email',
                  style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
              Expanded(child: Divider(color: colorScheme.outlineVariant)),
            ],
          ),
          const Gap(16),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
              labelText: 'Full Name',
              hintText: 'e.g. Grace Wanjiku',
            ),
          ),
          const Gap(12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.call_outlined, size: 20),
              labelText: 'Kenyan M-Pesa Phone',
              hintText: '0712 345 678',
            ),
          ),
          const Gap(12),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.email_outlined, size: 20),
              labelText: 'Email Address',
              hintText: 'you@example.com',
            ),
          ),
          const Gap(12),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              labelText: 'Create Password (min 8 chars)',
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const Gap(12),
          TextField(
            controller: _inviteCtrl,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.confirmation_number_outlined, size: 20),
              labelText: 'Chama Invite Code (optional)',
              hintText: 'Leave blank to start your own Chama',
            ),
          ),
          const Gap(14),
          Text(
            'Preferred Reminders Channel',
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'WHATSAPP',
                icon: Icon(Icons.chat_rounded, size: 17),
                label: Text('WhatsApp'),
              ),
              ButtonSegment(
                value: 'SMS',
                icon: Icon(Icons.sms_outlined, size: 17),
                label: Text('SMS'),
              ),
            ],
            selected: {_preferredChannel},
            onSelectionChanged: (sel) => setState(() => _preferredChannel = sel.first),
          ),
          const Gap(22),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: busy ? null : () => unawaited(_submitSignUp()),
              child: Text(auth.isBusy ? 'Creating Account...' : 'Create Account'),
            ),
          ),
          const Gap(12),
          TextButton(
            onPressed: busy ? null : () => _switchMode(_AuthViewMode.signIn),
            child: const Text(
              'Already have an account? Sign In',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const new({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: colorScheme.onErrorContainer),
          const Gap(8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: colorScheme.onErrorContainer,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleActionButton extends StatelessWidget {
  const new({required this.onPressed, this.label = 'Continue with Google', this.busy = false});

  final VoidCallback? onPressed;
  final String label;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark ? colorScheme.surfaceContainerHigh : Colors.white,
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: colorScheme.outline, width: 1.15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              )
            else
              const _GoogleGMark(size: 21),
            const Gap(10),
            Flexible(
              child: Text(
                busy ? 'Connecting to Google...' : label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleGMark extends StatelessWidget {
  const new({this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.18;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);

    Paint arcPaint(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // 4-color Google G arcs
    canvas
      ..drawArc(rect, -0.55, 1.5, false, arcPaint(const Color(0xFF4285F4)))
      ..drawArc(rect, 0.95, 1.45, false, arcPaint(const Color(0xFF34A853)))
      ..drawArc(rect, 2.40, 1.15, false, arcPaint(const Color(0xFFFBBC05)))
      ..drawArc(rect, 3.55, 1.75, false, arcPaint(const Color(0xFFEA4335)));

    // Horizontal blue bar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.52, size.height * 0.50),
      Offset(size.width * 0.92, size.height * 0.50),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
