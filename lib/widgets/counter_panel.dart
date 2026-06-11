import 'package:flutter/material.dart';

import '../services/stats_service.dart';
import '../theme.dart';

/// データカウンター風の集計パネル（月間/年間共用）
class CounterPanel extends StatelessWidget {
  final String label;
  final Stats st;
  const CounterPanel({super.key, required this.label, required this.st});

  @override
  Widget build(BuildContext context) {
    final main = signColor(st.y);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.line),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF10141B), Color(0xFF0D1016)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label（全種別合計）',
              style: const TextStyle(
                  fontSize: 11, color: C.mut, letterSpacing: 2.2)),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: signed(st.y)),
              const TextSpan(
                  text: ' 円',
                  style: TextStyle(fontSize: 15, color: C.mut)),
            ]),
            style: TextStyle(
              fontFamily: ledFont,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: main,
              height: 1.2,
              shadows: [Shadow(color: main.withOpacity(.45), blurRadius: 14)],
            ),
          ),
          const SizedBox(height: 8),
          _row([
            _cell(signed(st.ySlot), 'スロット', color: signColor(st.ySlot)),
            _cell(signed(st.yPachi), 'パチンコ', color: signColor(st.yPachi)),
          ]),
          const SizedBox(height: 8),
          _row([
            _cell(signed(st.yKoei), '公営競技', color: signColor(st.yKoei)),
            _cell(signed(st.yTcg), 'トレカ', color: signColor(st.yTcg)),
          ]),
          const SizedBox(height: 8),
          _row([
            _cell(signed(st.cSlot), '差枚', color: signColor(st.cSlot)),
            _cell(signed(st.cPachi), '差玉', color: signColor(st.cPachi)),
            _cell(
                '${st.w}勝${st.l}敗'
                '${st.winRate == null ? '' : ' (${st.winRate!.round()}%)'}',
                '勝率'),
          ]),
          const SizedBox(height: 8),
          _row([
            _cell('${st.n}日', '稼働'),
            _cell(st.n > 0 ? signed(st.mx) : '—', '最大勝ち',
                color: st.n > 0 ? signColor(st.mx) : C.txt),
            _cell(st.n > 0 ? signed(st.mn) : '—', '最大負け',
                color: st.n > 0 ? signColor(st.mn) : C.txt),
          ]),
          const SizedBox(height: 8),
          _row([
            _cell(comma(st.iy), '投資(円)'),
            _cell(comma(st.ry), '回収(円)'),
            _cell(
                st.recovery == null
                    ? '—'
                    : '${(st.recovery! * 10).round() / 10}%',
                '回収率',
                color: st.recovery == null
                    ? C.txt
                    : signColor(st.ry - st.iy)),
          ]),
        ],
      ),
    );
  }

  Widget _row(List<Widget> cells) => Row(
        children: cells.map((c) => Expanded(child: c)).toList(),
      );

  Widget _cell(String v, String k, {Color color = C.txt}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(v,
              style: TextStyle(
                  fontFamily: ledFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color)),
          Text(k,
              style: const TextStyle(
                  fontSize: 9.5, color: C.mut, letterSpacing: 1.4)),
        ],
      );
}
