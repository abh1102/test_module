import 'package:dio/dio.dart';

import '../../models/visit.dart';
import 'visit_remote_data_source.dart';

class DioVisitRemoteDataSource implements VisitRemoteDataSource {
  DioVisitRemoteDataSource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  void configure(String baseUrl) {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    );
  }

  @override
  Future<void> uploadVisit(
    Visit visit, {
    required String idempotencyKey,
  }) async {
    await _dio.post<void>(
      '/visits',
      data: {
        'id': visit.id,
        'shopName': visit.shopName,
        'outcome': visit.outcome,
        'note': visit.note,
        'createdAt': visit.createdAt.toIso8601String(),
      },
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
  }
}
