import 'package:flutter/material.dart';

import '../models/day_record.dart';
import '../repo.dart';
import '../services/stats_service.dart';
import '../theme.dart';
import '../widgets/counter_panel.dart';

class YearScreen extends StatelessWidget {
  final Repo repo;
  final int year;
  final ValueChanged<int> onYearChanged;
  final void Function(int year, int month) onOpenMonth;

  const YearScreen({
    super.key,
    required this.repo,
    required this.year,
    required this.onYearChanged,
    required this.onOpenMonth,
  });

  @override
  Widget build(BuildContext context) {
    final st = StatsService.compute(repo.year(year));
    final monthly = List.generate(
        12, (m) => StatsService.compute(repo.month(year, m + 1)));
    var maxAbs = 1;
    for (final s in monthly) {
      if (s.y.abs() > maxAbs) maxAbs = s.y.abs();
    }
    final machines = StatsService.byMachine(repo.year(year));
    final koeis = StatsService.byKoei(repo.year(year));
    final tcgs = StatsService.byTcg(repo.year(year));

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: C.mut),
                onPressed: () => onYearChanged(year - 1),
              ),
              SizedBox(
                width: 110,
                child: Center(
                  child: Text('$year年',
                      style: const TextStyle(
                          fontFamily: ledFont,
                          fontSize: 19,
                          fontWeight: FontWeight.w600)),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: C.mut),
                onPressed: () => onYearChanged(year + 1),
              ),
            ],
          ),
        ),
        CounterPanel(label: '年間収支', st: st),
        ...List.generate(12, (m) => _monthRow(m + 1, monthly[m], maxAbs)),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text('機種別収支（スロット・パチンコ / 年間）',
              style:
                  TextStyle(fontSize: 12, color: C.mut, letterSpacing: 2)),
        ),
        if (machines.isEmpty)
          const Padding(
            padding: EdgeInsets.all(14),
            child: Center(
                child: Text('機種名を入力した記録が表示される',
                    style: TextStyle(fontSize: 13, color: C.mut))),
          ),
        ...machines.map(_machineRow),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text('公営競技 種目別収支（年間）',
              style:
                  TextStyle(fontSize: 12, color: C.mut, letterSpacing: 2)),
        ),
        if (koeis.isEmpty)
          const Padding(
            padding: EdgeInsets.all(14),
            child: Center(
                child: Text('競馬・競艇・競輪の記録が表示される',
                    style: TextStyle(fontSize: 13, color: C.mut))),
          ),
        ...koeis.map(_koeiRow),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text('トレカ別収支（年間）',
              style:
                  TextStyle(fontSize: 12, color: C.mut, letterSpacing: 2)),
        ),
        if (tcgs.isEmpty)
          const Padding(
            padding: EdgeInsets.all(14),
            child: Center(
                child: Text('トレカの記録が表示される',
                    style: TextStyle(fontSize: 13, color: C.mut))),
          ),
        ...tcgs.map(_tcgRow),
      ],
    );
  }

  Widget _monthRow(int m, Stats s, int maxAbs) {
    return InkWell(
      onTap: () => onOpenMonth(year, m),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: C.line))),
        child: Row(
          children: [
            SizedBox(
                width: 38,
                child: Text('$m月',
                    style: const TextStyle(
                        fontFamily: ledFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: C.mut))),
            Expanded(child: _bar(s, maxAbs)),
            const SizedBox(width: 10),
            SizedBox(
              width: 120,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(s.n > 0 ? signed(s.y) : '—',
                      style: TextStyle(
                          fontFamily: ledFont,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: s.n > 0 ? signColor(s.y) : C.mut)),
                  if (s.n > 0)
                    Text('${s.n}日稼働',
                        style:
                            const TextStyle(fontSize: 10.5, color: C.mut)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(Stats s, int maxAbs) {
    return SizedBox(
      height: 22,
      child: LayoutBuilder(builder: (ctx, bc) {
        final half = bc.maxWidth / 2;
        final w = s.n > 0 ? (s.y.abs() / maxAbs) * half : 0.0;
        return Stack(children: [
          Container(
              decoration: BoxDecoration(
                  color: C.panel, borderRadius: BorderRadius.circular(5))),
          if (w > 0)
            Positioned(
              left: s.y >= 0 ? half : half - w,
              width: w,
              top: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: (s.y >= 0 ? C.pos : C.neg).withOpacity(.55),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          Positioned(
              left: half - 0.5,
              width: 1,
              top: 0,
              bottom: 0,
              child: Container(color: C.line)),
        ]);
      }),
    );
  }

  Widget _machineRow(MachineStat m) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: C.line))),
      child: Row(
        children: [
          Text(m.t.short,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: typeColor(m.t))),
          const SizedBox(width: 8),
          Expanded(
              child: Text(m.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14))),
          const SizedBox(width: 8),
          Text('${m.n}回',
              style: const TextStyle(fontSize: 11, color: C.mut)),
          const SizedBox(width: 10),
          Text('${signed(m.y)}円 / ${signed(m.c)}${m.t.unit}',
              style: TextStyle(
                  fontFamily: ledFont,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: signColor(m.y))),
        ],
      ),
    );
  }

  Widget _tcgRow(TcgStat t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: C.line))),
      child: Row(
        children: [
          const Text('ト',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: C.pur)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(t.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14))),
          const SizedBox(width: 8),
          Text('${comma(t.count)}個',
              style: const TextStyle(fontSize: 11, color: C.mut)),
          const SizedBox(width: 10),
          Text('${signed(t.y)}円',
              style: TextStyle(
                  fontFamily: ledFont,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: signColor(t.y))),
        ],
      ),
    );
  }

  Widget _koeiRow(KoeiStat k) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: C.line))),
      child: Row(
        children: [
          const Text('公',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: C.grn)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(k.kind.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14))),
          const SizedBox(width: 8),
          Text(
              '${k.n}日'
              '${k.recovery == null ? '' : ' / 回収${(k.recovery! * 10).round() / 10}%'}',
              style: const TextStyle(fontSize: 11, color: C.mut)),
          const SizedBox(width: 10),
          Text('${signed(k.y)}円',
              style: TextStyle(
                  fontFamily: ledFont,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: signColor(k.y))),
        ],
      ),
    );
  }
}
