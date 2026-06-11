import 'package:flutter/material.dart';

import '../models/day_record.dart';
import '../repo.dart';
import '../theme.dart';
import 'entry_sheet.dart';

/// 日別シート: その日の記録一覧 + 種別を選んで追加/編集
class DaySheet extends StatefulWidget {
  final DateTime date;
  final Repo repo;
  final VoidCallback onChanged;
  const DaySheet({
    super.key,
    required this.date,
    required this.repo,
    required this.onChanged,
  });

  @override
  State<DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<DaySheet> {
  String get _key =>
      Repo.key(widget.date.year, widget.date.month, widget.date.day);

  Future<void> _openForm(EntryType t, {int? index}) async {
    final rec = widget.repo.data[_key];
    final existing = index == null ? null : rec!.entries[index];

    Future<void> onSave(Entry? e) async {
      final r = widget.repo.data[_key] ?? DayRecord();
      if (e == null) {
        if (index != null) r.entries.removeAt(index);
      } else if (index != null) {
        r.entries[index] = e;
      } else {
        r.entries.add(e);
      }
      await widget.repo.putDay(_key, r);
      widget.onChanged();
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => switch (t) {
        EntryType.tcg => TcgEntrySheet(
            date: widget.date, existing: existing, onSave: onSave),
        EntryType.koei => KoeiEntrySheet(
            date: widget.date, existing: existing, onSave: onSave),
        _ => GameEntrySheet(
            type: t,
            date: widget.date,
            existing: existing,
            onSave: onSave),
      },
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const wd = ['月', '火', '水', '木', '金', '土', '日'];
    final d = widget.date;
    final rec = widget.repo.data[_key];
    final entries = rec?.entries ?? const <Entry>[];
    final total = rec?.y ?? 0;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${d.year}年${d.month}月${d.day}日 (${wd[d.weekday - 1]})',
                    style: const TextStyle(
                        fontFamily: ledFont,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                if (entries.isNotEmpty)
                  Text.rich(
                    TextSpan(children: [
                      const TextSpan(
                          text: '合計 ',
                          style: TextStyle(fontSize: 11, color: C.mut)),
                      TextSpan(
                        text: '${signed(total)}円',
                        style: TextStyle(
                            fontFamily: ledFont,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: signColor(total)),
                      ),
                    ]),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text('記録なし。下のボタンから追加',
                      style: TextStyle(fontSize: 13, color: C.mut)),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: entries.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: C.line, height: 1),
                  itemBuilder: (ctx, i) => _entryRow(entries[i], i),
                ),
              ),
            const SizedBox(height: 14),
            LayoutBuilder(builder: (ctx, bc) {
              final w = (bc.maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: EntryType.values.map((t) {
                  return SizedBox(
                    width: w,
                    child: OutlinedButton(
                      onPressed: () => _openForm(t),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: typeColor(t),
                        side: BorderSide(
                            color: typeColor(t).withOpacity(.55)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('＋${t.label}',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _entryRow(Entry e, int index) {
    return InkWell(
      onTap: () => _openForm(e.t, index: index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: typeColor(e.t)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(e.t.short,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: typeColor(e.t))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14)),
                  if (e.t == EntryType.tcg && e.count > 0)
                    Text('${comma(e.unitPrice)}円 × ${comma(e.count)}個',
                        style: const TextStyle(
                            fontSize: 10.5, color: C.mut)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${signed(e.y)}円',
                    style: TextStyle(
                        fontFamily: ledFont,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: signColor(e.y))),
                if (e.t != EntryType.tcg)
                  Text('${signed(e.c)}${e.t.unit}',
                      style:
                          const TextStyle(fontSize: 10.5, color: C.mut)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
