import 'package:flutter/material.dart';

import 'models/day_record.dart';

/// カラーパレット（データカウンターLED風）
class C {
  static const bg = Color(0xFF0C0E12); // 筐体ブラック
  static const panel = Color(0xFF151A22);
  static const panel2 = Color(0xFF1B212C);
  static const line = Color(0xFF252D3A);
  static const txt = Color(0xFFE8ECF4);
  static const mut = Color(0xFF8B93A7);
  static const pos = Color(0xFF45F58F); // 出玉グリーン
  static const neg = Color(0xFFFF5C6C); // 赤LED
  static const amb = Color(0xFFFFB347); // アンバー
  static const blu = Color(0xFF7FB8FF); // パチンコ
  static const pur = Color(0xFFC792EA); // トレカ
  static const grn = Color(0xFF7FE0A0); // 公営競技
}

/// 種別アクセント色
Color typeColor(EntryType t) => switch (t) {
      EntryType.slot => C.amb,
      EntryType.pachi => C.blu,
      EntryType.koei => C.grn,
      EntryType.tcg => C.pur,
    };

const ledFont = 'LED';

Color signColor(num v) => v > 0 ? C.pos : (v < 0 ? C.neg : C.amb);

/// 3桁カンマ区切り（絶対値）
String comma(num n) {
  final s = n.abs().round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// 符号付きカンマ区切り
String signed(num n) => (n > 0 ? '+' : (n < 0 ? '−' : '±')) + comma(n);

/// カレンダーセル用の省略表記（±1.5万など）
String abbr(num n) {
  final a = n.abs();
  final s = n > 0 ? '+' : (n < 0 ? '−' : '±');
  if (a >= 10000) {
    final m = a / 10000;
    var t = m >= 100
        ? m.round().toString()
        : ((m * 10).round() / 10).toString();
    if (t.endsWith('.0')) t = t.substring(0, t.length - 2);
    return '$s$t万';
  }
  return s + comma(n);
}
