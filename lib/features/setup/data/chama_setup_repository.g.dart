// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chama_setup_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chamaSetupRepository)
final chamaSetupRepositoryProvider = ChamaSetupRepositoryProvider._();

final class ChamaSetupRepositoryProvider
    extends
        $FunctionalProvider<
          ChamaSetupRepository,
          ChamaSetupRepository,
          ChamaSetupRepository
        >
    with $Provider<ChamaSetupRepository> {
  ChamaSetupRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chamaSetupRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chamaSetupRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChamaSetupRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChamaSetupRepository create(Ref ref) {
    return chamaSetupRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChamaSetupRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChamaSetupRepository>(value),
    );
  }
}

String _$chamaSetupRepositoryHash() =>
    r'a21d7788608f5b515f1a0fd7e043d19346d5cda6';
