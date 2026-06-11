import 'package:flutter/material.dart';

import '../models/day_record.dart';
import '../repo.dart';
import '../services/stats_service.dart';
import '../theme.dart';
import '../widgets/counter_panel.dart';
import '../widgets/day_sheet.dart';

class CalendarScreen extends StatelessWidget {
  final Repo repo;
  final DateTime month; // 月初日
  final ValueChanged<DateTime> onMonthChanged;
  final VoidCallback onDataChanged;

  const CalendarScreen({
    super.key,
    required this.repo,
    required this.month,
    required this.onMonthChanged,
    required this.onDataChanged,
  });

  void _openDay(BuildContext context, int day) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => DaySheet(
        date: DateTime(month.year, month.month, day),
        repo: repo,
        onChanged: onDataChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = StatsService.compute(repo.month(month.year, month.month));
    final first = DateTime(month.year, month.month, 1);
    final lead = first.weekday % 7; // 日曜始まり
    final days = DateTime(month.year, month.month + 1, 0).day;
    final now = DateTime.now();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v < -250) {
          // 左スワイプ → 翌月
          onMonthChanged(DateTime(month.year, month.month + 1, 1));
        } else if (v > 250) {
          // 右スワイプ → 前月
          onMonthChanged(DateTime(month.year, month.month - 1, 1));
        }
      },
      child: ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        _nav(context),
        CounterPanel(label: '月間収支', st: st),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(children: [
            Row(
              children: List.generate(7, (i) {
                const w = ['日', '月', '火', '水', '木', '金', '土'];
                final col = i == 0
                    ? const Color(0xFFFF8A95)
                    : (i == 6 ? C.blu : C.mut);
                return Expanded(
                    child: Center(
                        child: Text(w[i],
                            style: TextStyle(fontSize: 11, color: col))));
              }),
            ),
            const SizedBox(height: 4),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 3,
                crossAxisSpacing: 3,
                childAspectRatio: 0.74,
              ),
              itemCount: lead + days,
              itemBuilder: (ctx, i) {
                if (i < lead) return const SizedBox.shrink();
                final d = i - lead + 1;
                final isToday = now.year == month.year &&
                    now.month == month.month &&
                    now.day == d;
                final r = repo.data[Repo.key(month.year, month.month, d)];
                return _cell(ctx, d, r, isToday);
              },
            ),
          ]),
        ),
      ],
      ),
    );
  }

  Widget _nav(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: C.mut),
              onPressed: () => onMonthChanged(
                  DateTime(month.year, month.month - 1, 1)),
            ),
            SizedBox(
              width: 140,
              child: Center(
                child: Text('${month.year}年${month.month}月',
                    style: const TextStyle(
                        fontFamily: ledFont,
                        fontSize: 19,
                        fontWeight: FontWeight.w600)),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: C.mut),
              onPressed: () => onMonthChanged(
                  DateTime(month.year, month.month + 1, 1)),
            ),
            const SizedBox(width: 4),
            OutlinedButton(
              onPressed: () {
                final n = DateTime.now();
                onMonthChanged(DateTime(n.year, n.month, 1));
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: C.amb,
                side: const BorderSide(color: C.line),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                visualDensity: VisualDensity.compact,
                shape: const StadiumBorder(),
              ),
              child: const Text('今日', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      );

  Widget _cell(BuildContext context, int d, DayRecord? r, bool isToday) {
    final hasData = r != null && !r.isEmpty;
    return Material(
      color: C.panel,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _openDay(context, d),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: isToday ? Border.all(color: C.amb) : null,
          ),
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            children: [
              Text('$d',
                  style: TextStyle(
                      fontSize: 11,
                      color: isToday ? C.amb : C.mut,
                      fontWeight:
                          isToday ? FontWeight.w700 : FontWeight.w400)),
              if (hasData) ...[
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(abbr(r.y),
                      style: TextStyle(
                          fontFamily: ledFont,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: signColor(r.y))),
                ),
                const SizedBox(height: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: EntryType.values
                      .where(r.types.contains)
                      .map((t) => Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 1.5),
                            child: Text(t.short,
                                style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    color: typeColor(t))),
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
