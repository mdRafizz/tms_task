// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_events.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticeEvents)
final noticeEventsProvider = NoticeEventsProvider._();

final class NoticeEventsProvider
    extends $NotifierProvider<NoticeEvents, NoticeEvent?> {
  NoticeEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeEventsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeEventsHash();

  @$internal
  @override
  NoticeEvents create() => NoticeEvents();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeEvent? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeEvent?>(value),
    );
  }
}

String _$noticeEventsHash() => r'4cd7609b83e8b65d9ecd614db9c4728c11680a9e';

abstract class _$NoticeEvents extends $Notifier<NoticeEvent?> {
  NoticeEvent? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeEvent?, NoticeEvent?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeEvent?, NoticeEvent?>,
              NoticeEvent?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
