// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PrivacyBlurController)
final privacyBlurControllerProvider = PrivacyBlurControllerProvider._();

final class PrivacyBlurControllerProvider
    extends $NotifierProvider<PrivacyBlurController, bool> {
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
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$privacyBlurControllerHash() =>
    r'87a08caf9278e57027aa943428177a61c46176d5';

abstract class _$PrivacyBlurController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
