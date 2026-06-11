import '../models/day_record.dart';

/// 集計結果（全種別合算 + 種別内訳）
class Stats {
  int y = 0; // 合計収支（全種別）
  int ySlot = 0; // スロット収支
  int yPachi = 0; // パチンコ収支
  int yKoei = 0; // 公営競技収支
  int yTcg = 0; // トレカ収支
  int cSlot = 0; // 差枚合計
  int cPachi = 0; // 差玉合計
  int w = 0; // 勝ち日数（日合計ベース）
  int l = 0; // 負け日数
  int n = 0; // 稼働日数
  int iy = 0; // 投資合計（円換算・全種別）
  int ry = 0; // 回収合計（円換算・全種別）
  int mx = 0; // 最大勝ち（日）
  int mn = 0; // 最大負け（日）

  double? get winRate => (w + l) > 0 ? w * 100 / (w + l) : null;
  double? get recovery => iy > 0 ? ry * 100 / iy : null;
  int get avg => n > 0 ? (y / n).round() : 0;
}

/// 機種別集計（スロット・パチンコ）
class MachineStat {
  final String name;
  EntryType t;
  int y = 0;
  int c = 0;
  int n = 0;
  MachineStat(this.name, this.t);
}

/// トレカ別集計
class TcgStat {
  final String name;
  int count = 0;
  int invest = 0;
  int sell = 0;
  int get y => sell - invest;
  TcgStat(this.name);
}

/// 公営競技の種目別集計
class KoeiStat {
  final RaceKind kind;
  int y = 0;
  int iy = 0;
  int ry = 0;
  int n = 0;
  double? get recovery => iy > 0 ? ry * 100 / iy : null;
  KoeiStat(this.kind);
}

class StatsService {
  static Stats compute(Iterable<DayRecord> days) {
    final s = Stats();
    int? mx, mn;
    for (final d in days) {
      if (d.isEmpty) continue;
      s.n++;
      final dy = d.y;
      s.y += dy;
      if (dy > 0) {
        s.w++;
      } else if (dy < 0) {
        s.l++;
      }
      mx = (mx == null || dy > mx) ? dy : mx;
      mn = (mn == null || dy < mn) ? dy : mn;
      for (final e in d.entries) {
        s.iy += e.invest;
        s.ry += e.recover;
        switch (e.t) {
          case EntryType.slot:
            s.ySlot += e.y;
            s.cSlot += e.c;
          case EntryType.pachi:
            s.yPachi += e.y;
            s.cPachi += e.c;
          case EntryType.koei:
            s.yKoei += e.y;
          case EntryType.tcg:
            s.yTcg += e.y;
        }
      }
    }
    s.mx = mx ?? 0;
    s.mn = mn ?? 0;
    return s;
  }

  /// 機種別収支（スロット・パチンコ / 収支降順）
  static List<MachineStat> byMachine(Iterable<DayRecord> days) {
    final map = <String, MachineStat>{};
    for (final d in days) {
      for (final e in d.entries) {
        if (!e.t.hasDiff) continue; // スロット・パチンコのみ
        final name = e.ki.trim();
        if (name.isEmpty) continue;
        final m = map.putIfAbsent(name, () => MachineStat(name, e.t));
        m.y += e.y;
        m.c += e.c;
        m.n++;
        m.t = e.t;
      }
    }
    return map.values.toList()..sort((a, b) => b.y.compareTo(a.y));
  }

  /// 公営競技の種目別収支（競馬/競艇/競輪）
  static List<KoeiStat> byKoei(Iterable<DayRecord> days) {
    final map = <RaceKind, KoeiStat>{};
    for (final d in days) {
      for (final e in d.entries) {
        if (e.t != EntryType.koei) continue;
        final m = map.putIfAbsent(e.kind, () => KoeiStat(e.kind));
        m.y += e.y;
        m.iy += e.iy;
        m.ry += e.ry;
        m.n++;
      }
    }
    final list = map.values.toList()
      ..sort((a, b) => a.kind.index.compareTo(b.kind.index));
    return list;
  }

  /// トレカ別収支（収支降順）
  static List<TcgStat> byTcg(Iterable<DayRecord> days) {
    final map = <String, TcgStat>{};
    for (final d in days) {
      for (final e in d.entries) {
        if (e.t != EntryType.tcg) continue;
        final name = e.name.trim().isEmpty ? '（名称未入力）' : e.name.trim();
        final m = map.putIfAbsent(name, () => TcgStat(name));
        m.count += e.count;
        m.invest += e.invest;
        m.sell += e.sellPrice;
      }
    }
    return map.values.toList()..sort((a, b) => b.y.compareTo(a.y));
  }
}
