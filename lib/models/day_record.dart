/// 記録の種別
enum EntryType { slot, pachi, tcg }

extension EntryTypeX on EntryType {
  String get label => switch (this) {
        EntryType.slot => 'スロット',
        EntryType.pachi => 'パチンコ',
        EntryType.tcg => 'トレカ',
      };
  String get short => switch (this) {
        EntryType.slot => 'ス',
        EntryType.pachi => 'パ',
        EntryType.tcg => 'ト',
      };
  /// 差枚/差玉の単位
  String get unit => switch (this) {
        EntryType.slot => '枚',
        EntryType.pachi => '玉',
        EntryType.tcg => '',
      };
  String get diffLabel => switch (this) {
        EntryType.slot => '差枚',
        EntryType.pachi => '差玉',
        EntryType.tcg => '',
      };
}

/// 1件の記録。スロット/パチンコは投資・回収、トレカは単価×個数と買取価格。
class Entry {
  EntryType t;
  // スロット/パチンコ
  int iy; // 投資（円）
  int ry; // 回収（円）
  int ic; // 投資（枚/玉）
  int rc; // 回収（枚/玉）
  String ki; // 機種名
  String ten; // 店名
  // トレカ
  String name; // 商品名
  int unitPrice; // 購入金額（1パック/ボックス）
  int count; // 個数
  int sellPrice; // 買取価格（合計）
  String memo;

  Entry({
    this.t = EntryType.slot,
    this.iy = 0,
    this.ry = 0,
    this.ic = 0,
    this.rc = 0,
    this.ki = '',
    this.ten = '',
    this.name = '',
    this.unitPrice = 0,
    this.count = 0,
    this.sellPrice = 0,
    this.memo = '',
  });

  /// 投資額（円換算）
  int get invest => t == EntryType.tcg ? unitPrice * count : iy;

  /// 回収額（円換算）
  int get recover => t == EntryType.tcg ? sellPrice : ry;

  /// 収支（買取価格はプラス側に算入）
  int get y => recover - invest;

  /// 差枚（slot）/ 差玉（pachi）。トレカは0。
  int get c => t == EntryType.tcg ? 0 : rc - ic;

  bool get isEmpty =>
      iy == 0 && ry == 0 && ic == 0 && rc == 0 &&
      unitPrice == 0 && count == 0 && sellPrice == 0 &&
      ki.isEmpty && ten.isEmpty && name.isEmpty && memo.isEmpty;

  /// 一覧表示用タイトル
  String get title => switch (t) {
        EntryType.tcg => name.isEmpty ? 'トレカ' : name,
        _ => ki.isEmpty ? t.label : ki,
      };

  factory Entry.fromJson(Map<String, dynamic> j) {
    int v(String k) => (j[k] is num) ? (j[k] as num).round() : 0;
    String s(String k) => j[k]?.toString() ?? '';
    final t = EntryType.values.firstWhere(
      (e) => e.name == s('t'),
      orElse: () => EntryType.slot,
    );
    return Entry(
      t: t,
      iy: v('iy'), ry: v('ry'), ic: v('ic'), rc: v('rc'),
      ki: s('ki'), ten: s('ten'),
      name: s('name'),
      unitPrice: v('up'), count: v('ct'), sellPrice: v('sp'),
      memo: s('memo'),
    );
  }

  Map<String, dynamic> toJson() => {
        't': t.name,
        if (t != EntryType.tcg) ...{
          'iy': iy, 'ry': ry, 'ic': ic, 'rc': rc,
          'ki': ki, 'ten': ten,
        },
        if (t == EntryType.tcg) ...{
          'name': name, 'up': unitPrice, 'ct': count, 'sp': sellPrice,
        },
        'y': y,
        'c': c,
        'memo': memo,
      };
}

/// 1日分（複数記録を保持）
class DayRecord {
  List<Entry> entries;
  DayRecord({List<Entry>? entries}) : entries = entries ?? [];

  int get y => entries.fold(0, (a, e) => a + e.y);
  int get cSlot => entries
      .where((e) => e.t == EntryType.slot)
      .fold(0, (a, e) => a + e.c);
  int get cPachi => entries
      .where((e) => e.t == EntryType.pachi)
      .fold(0, (a, e) => a + e.c);
  bool get isEmpty => entries.isEmpty;
  Set<EntryType> get types => entries.map((e) => e.t).toSet();

  /// 新形式 {"e":[...]} / 旧形式（1日1スロット記録, Web版含む）の両方を受ける
  factory DayRecord.fromJson(dynamic j) {
    if (j is Map && j['e'] is List) {
      return DayRecord(
        entries: (j['e'] as List)
            .whereType<Map>()
            .map((m) => Entry.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
      );
    }
    if (j is Map) {
      final m = Map<String, dynamic>.from(j);
      int v(String k) => (m[k] is num) ? (m[k] as num).round() : 0;
      String s(String k) => m[k]?.toString() ?? '';
      Entry e;
      if (m.containsKey('iy') || m.containsKey('ry')) {
        e = Entry(
            t: EntryType.slot,
            iy: v('iy'), ry: v('ry'), ic: v('ic'), rc: v('rc'),
            ki: s('ki'), ten: s('ten'), memo: s('memo'));
      } else {
        // さらに古い形式（収支のみ）: 負け=投資, 勝ち=回収
        final oy = v('y'), oc = v('c');
        e = Entry(
            t: EntryType.slot,
            iy: oy < 0 ? -oy : 0, ry: oy > 0 ? oy : 0,
            ic: oc < 0 ? -oc : 0, rc: oc > 0 ? oc : 0,
            ki: s('ki'), ten: s('ten'), memo: s('memo'));
      }
      return DayRecord(entries: e.isEmpty ? [] : [e]);
    }
    return DayRecord();
  }

  Map<String, dynamic> toJson() => {
        'e': entries.map((e) => e.toJson()).toList(),
        'y': y,
      };
}
