import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/notices/data/mock_notices_adapter.dart';
import '../../features/notices/data/notices_api.dart';
import '../../features/notices/data/notices_local_store.dart';
import '../../features/notices/data/notices_repository_impl.dart';
import '../../features/notices/domain/notices_repository.dart';
import '../debug/debug_switch.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) =>
    throw UnimplementedError('Override sharedPreferencesProvider in main()');

@Riverpod(keepAlive: true)
DebugSwitch debugSwitch(Ref ref) => DebugSwitch();

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final client = Dio(BaseOptions(baseUrl: 'https://mock.notice101.app'));
  client.httpClientAdapter = MockNoticesAdapter(
    debug: ref.watch(debugSwitchProvider),
  );
  return client;
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) => NoticesRepositoryImpl(
  api: NoticesApi(ref.watch(dioProvider)),
  store: NoticesLocalStore(ref.watch(sharedPreferencesProvider)),
);
