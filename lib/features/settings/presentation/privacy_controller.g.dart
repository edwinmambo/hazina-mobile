// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// User-scoped Privacy Blur state: tied to the signed-in user's ID so switching
/// accounts gives each user their own privacy preference (while device-level
/// settings like ThemeMode remain shared across the application).

@ProviderFor(PrivacyBlurController)
final privacyBlurControllerProvider = PrivacyBlurControllerProvider._();

/// User-scoped Privacy Blur state: tied to the signed-in user's ID so switching
/// accounts gives each user their own privacy preference (while device-level
/// settings like ThemeMode remain shared across the application).
final class PrivacyBlurControllerProvider extends $NotifierProvider<PrivacyBlurController, bool> {
  /// User-scoped Privacy Blur state: tied to the signed-in user's ID so switching
  /// accounts gives each user their own privacy preference (while device-level
  /// settings like ThemeMode remain shared across the application).
  PrivacyBlurControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'privacyBlurControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$privacyBlurControllerHash();

  @$internal
  @override
  PrivacyBlurController create() => PrivacyBlurController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$privacyBlurControllerHash() => r'f1584fc7350c5dbfee43462bb51621a4b11d9082';

/// User-scoped Privacy Blur state: tied to the signed-in user's ID so switching
/// accounts gives each user their own privacy preference (while device-level
/// settings like ThemeMode remain shared across the application).

abstract class _$PrivacyBlurController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
