import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../models/visit.dart';
import 'visit_remote_data_source.dart';

class MockVisitRemoteDataSource implements VisitRemoteDataSource {
  MockVisitRemoteDataSource({this.delay = const Duration(milliseconds: 350)});

  final Duration delay;
  final Set<String> receivedIds = {};
  final List<String> attemptedIds = [];
  final RxBool shouldFail = false.obs;

  @override
  Future<void> uploadVisit(
    Visit visit, {
    required String idempotencyKey,
  }) async {
    attemptedIds.add(idempotencyKey);
    await Future<void>.delayed(delay);
    if (shouldFail.value) {
      throw DioException(
        requestOptions: RequestOptions(path: '/visits'),
        type: DioExceptionType.connectionError,
        message: 'Simulated API failure',
      );
    }
    receivedIds.add(idempotencyKey);
  }
}
