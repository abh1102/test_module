import 'package:hive/hive.dart';

import '../../models/visit.dart';

class HiveVisitDataSource {
  HiveVisitDataSource(this._box);

  final Box<Visit> _box;

  Future<void> save(Visit visit) => _box.put(visit.id, visit);

  List<Visit> getAll() => _box.values.toList(growable: false);

  Visit? getById(String id) => _box.get(id);
}
