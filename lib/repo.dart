import 'dart:convert';

import 'models/day_record.dart';
import 'services/storage_service.dart';

/// バック層の入口。メモリ上の全記録とJSONファイルDBを仲介する。
class Repo {
  final storage = StorageService();
  Map<String, DayRecord> data = {};

  static final _dateKey = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static String key(int y, int m, int d) =>
      '$y-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';

  Future<void> load() async {
    data = await storage.load();
  }

  Future<void> save() => storage.save(data);

  Future<void> putDay(String k, DayRecord? r) async {
    if (r == null || r.isEmpty) {
      data.remove(k);
    } else {
      data[k] = r;
    }
    await save();
  }

  Iterable<DayRecord> month(int y, int m) {
    final p = '$y-${m.toString().padLeft(2, '0')}-';
    return data.entries.where((e) => e.key.startsWith(p)).map((e) => e.value);
  }

  Iterable<DayRecord> year(int y) {
    final p = '$y-';
    return data.entries.where((e) => e.key.startsWith(p)).map((e) => e.value);
  }

  String exportJson() =>
      const JsonEncoder.withIndent(' ')
          .convert(data.map((k, v) => MapEntry(k, v.toJson())));

  /// JSON文字列を取り込み、追加・上書きした件数を返す。形式不正は-1。
  Future<int> importJson(String s) async {
    try {
      final raw = jsonDecode(s);
      if (raw is! Map) return -1;
      var count = 0;
      raw.forEach((k, v) {
        final ks = k.toString();
        if (_dateKey.hasMatch(ks) && v is Map) {
          final r = DayRecord.fromJson(v);
          if (!r.isEmpty) {
            data[ks] = r;
            count++;
          }
        }
      });
      if (count > 0) await save();
      return count;
    } catch (_) {
      return -1;
    }
  }

  Future<void> wipe() async {
    data = {};
    await save();
  }
}
