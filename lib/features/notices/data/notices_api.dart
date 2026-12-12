import 'package:dio/dio.dart';

import 'notice_dto.dart';

class NoticesApi {
  NoticesApi(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(res.data!);
  }

  Future<void> markRead(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/read');
  }

  Future<int> readAll() async {
    final res = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return (res.data!['updated'] as num).toInt();
  }
}
