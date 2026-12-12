import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../../core/debug/debug_switch.dart';

class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required DebugSwitch debug,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  }) : _debug = debug;

  final DebugSwitch _debug;
  final Duration loadDelay;
  final Duration saveDelay;
  List<Map<String, dynamic>>? _db;

  Future<List<Map<String, dynamic>>> _load() async {
    final cached = _db;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/mock/notices.json');
    final list = (jsonDecode(raw) as Map<String, dynamic>)['notices'] as List;
    return _db = [
      for (final e in list) Map<String, dynamic>.of(e as Map<String, dynamic>),
    ];
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') return _getNotices(options);
    if (method == 'POST' && path == '/notices/read-all') return _readAll();
    final match = RegExp(r'^/notices/([^/]+)/read$').firstMatch(path);
    if (method == 'POST' && match != null) return _readOne(match.group(1)!);
    return _json({'error': 'not_found'}, 404);
  }

  Future<ResponseBody> _getNotices(RequestOptions options) async {
    await Future<void>.delayed(loadDelay);
    if (_debug.failNextLoad.value) {
      _debug.failNextLoad.value = false;
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Debug: simulated network failure',
      );
    }
    final db = await _load();
    final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
    final now = DateTime.now().toUtc();
    final items = _debug.emptyList.value
        ? <Map<String, dynamic>>[]
        : [
            for (final n in db)
              if (!unreadOnly || n['is_read'] == false)
                {
                  ...n,
                  'published_at': now
                      .subtract(Duration(minutes: n['minutes_ago'] as int))
                      .toIso8601String(),
                }..remove('minutes_ago'),
          ];
    return _json({'server_time': now.toIso8601String(), 'notices': items}, 200);
  }

  Future<ResponseBody> _readOne(String id) async {
    await Future<void>.delayed(saveDelay);
    if (_consumeSaveFailure()) return _json({'error': 'server_error'}, 500);
    final db = await _load();
    final index = db.indexWhere((n) => n['id'] == id);
    if (index == -1) return _json({'error': 'not_found'}, 404);
    db[index]['is_read'] = true;
    return _json({'id': id, 'is_read': true}, 200);
  }

  Future<ResponseBody> _readAll() async {
    await Future<void>.delayed(saveDelay);
    if (_consumeSaveFailure()) return _json({'error': 'server_error'}, 500);
    final db = await _load();
    var updated = 0;
    for (final n in db) {
      if (n['is_read'] == false) {
        n['is_read'] = true;
        updated++;
      }
    }
    return _json({'updated': updated}, 200);
  }

  bool _consumeSaveFailure() {
    if (!_debug.failNextSave.value) return false;
    _debug.failNextSave.value = false;
    return true;
  }

  ResponseBody _json(Object body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
