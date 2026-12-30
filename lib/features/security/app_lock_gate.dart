import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/security/app_lock_controller.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps the authenticated app and locks balances behind Fingerprint/Face ID or a 4-digit PIN
/// when Quick Lock is enabled in Profile.
class HazinaAppLockGate extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<HazinaAppLockGate> createState() => _HazinaAppLockGateState();
}

class _HazinaAppLockGateState extends ConsumerState<HazinaAppLockGate> with WidgetsBindingObserver {
  String _pin = '';
  bool _biometricPrompted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      ref.read(appLockControllerProvider.notifier).lockNow();
      _biometricPrompted = false;
      _pin = '';
    }
  }

  Future<void> _onDigitTap(String digit) async {
    if (_pin.length >= 4) return;
    setState(() => _pin += digit);
    if (_pin.length == 4) {
      final ok = await ref.read(appLockControllerProvider.notifier).verifyPin(_pin);
      if (!mounted) return;
      if (!ok) {
        setState(() => _pin = '');
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final lockState = ref.watch(appLockControllerProvider);

    if (!auth.isAuthenticated || !lockState.enabled || !lockState.isLocked) {
      _biometricPrompted = false;
      return widget.child;
    }

    if (lockState.biometricEnabled && !_biometricPrompted) {
      _biometricPrompted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(ref.read(appLockControllerProvider.notifier).unlockWithBiometrics());
      });
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: Material(
            color: colorScheme.surface,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const HazinaLogoMark(size: 56),
                    const Gap(18),
                    Text(
                      'Welcome back, ${(auth.user?.fullName ?? 'Member').split(' ').first}',
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Gap(6),
                    Text(
                      'Enter your 4-digit PIN or use biometrics to unlock Hazina.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const Gap(28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Container(
                            width: 16,
                            height: 16,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < _pin.length
                                  ? colorScheme.primary
                                  : colorScheme.surfaceContainerHighest,
                              border: Border.all(
                                color: i < _pin.length ? colorScheme.primary : colorScheme.outline,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (lockState.errorMessage != null) ...[
                      const Gap(12),
                      Text(
                        lockState.errorMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                    const Gap(32),
                    SizedBox(
                      width: 260,
                      child: Wrap(
                        spacing: 18,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                            _PinKey(label: d, onTap: () => unawaited(_onDigitTap(d))),
                          if (lockState.biometricEnabled)
                            _PinIconKey(
                              icon: Icons.fingerprint_rounded,
                              onTap: () => unawaited(
                                ref.read(appLockControllerProvider.notifier).unlockWithBiometrics(),
                              ),
                            )
                          else
                            const SizedBox(width: 72, height: 64),
                          _PinKey(label: '0', onTap: () => unawaited(_onDigitTap('0'))),
                          _PinIconKey(icon: Icons.backspace_outlined, onTap: _onBackspace),
                        ],
                      ),
                    ),
                    const Gap(24),
                    TextButton(
                      onPressed: () =>
                          unawaited(ref.read(authControllerProvider.notifier).logout()),
                      child: const Text('Sign out & switch account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PinKey extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 72,
      height: 64,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Center(
            child: Text(label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    );
  }
}

class _PinIconKey extends StatelessWidget {
  const new({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 72,
      height: 64,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Center(child: Icon(icon, size: 24, color: colorScheme.primary)),
        ),
      ),
    );
  }
}
