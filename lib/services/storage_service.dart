import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/day_record.dart';

/// DB層: アプリ専用領域のJSONファイルに全記録を保存する。
/// 形式: { "YYYY-MM-DD": { iy, ry, ic, rc, y, c, ki, ten, memo }, ... }
class StorageService {
  static const fileName = 'slot_ledger.json';
  File? _file;

  Future<File> _getFile() async {
    if (_file != null) return _file!;
    final dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/$fileName');
    return _file!;
  }

  Future<String> filePath() async => (await _getFile()).path;

  Future<Map<String, DayRecord>> load() async {
    try {
      final f = await _getFile();
      if (!await f.exists()) return {};
      final raw = jsonDecode(await f.readAsString());
      if (raw is! Map) return {};
      final out = <String, DayRecord>{};
      raw.forEach((k, v) {
        if (v is Map) {
          final r = DayRecord.fromJson(v);
          if (!r.isEmpty) out[k.toString()] = r;
        }
      });
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<String, DayRecord> data) async {
    final f = await _getFile();
    final m = data.map((k, v) => MapEntry(k, v.toJson()));
    // 一時ファイル→rename で書き込み中クラッシュによる破損を防ぐ
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(const JsonEncoder.withIndent(' ').convert(m));
    await tmp.rename(f.path);
  }
}
