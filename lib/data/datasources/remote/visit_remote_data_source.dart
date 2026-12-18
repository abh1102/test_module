import '../../models/visit.dart';

abstract interface class VisitRemoteDataSource {
  Future<void> uploadVisit(Visit visit, {required String idempotencyKey});
}
