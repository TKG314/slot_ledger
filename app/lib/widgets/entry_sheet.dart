import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/day_record.dart';
import '../theme.dart';

/// 3桁カンマを打ちながら整形する入力フォーマッタ
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var d = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.isEmpty) return const TextEditingValue(text: '');
    if (d.length > 9) d = d.substring(0, 9);
    final t = comma(int.parse(d));
    return TextEditingValue(
        text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

int parseNum(TextEditingController c) =>
    int.tryParse(c.text.replaceAll(',', '')) ?? 0;

InputDecoration fieldDeco({String? hint}) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: C.mut),
      filled: true,
      fillColor: C.panel2,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: C.line)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: C.amb)),
    );

Widget fieldLabel(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(t,
          style: const TextStyle(
              fontSize: 11.5, color: C.mut, letterSpacing: 1.2)),
    );

Widget sheetHeader(DateTime d, EntryType t) {
  const wd = ['月', '火', '水', '木', '金', '土', '日'];
  return Row(children: [
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: typeColor(t)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(t.label,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: typeColor(t))),
    ),
    const SizedBox(width: 10),
    Text(
      '${d.year}年${d.month}月${d.day}日 (${wd[d.weekday - 1]})',
      style: const TextStyle(
          fontFamily: ledFont, fontSize: 17, fontWeight: FontWeight.w600),
    ),
  ]);
}

Widget actionButtons({
  required VoidCallback onSave,
  VoidCallback? onDelete,
}) {
  return Row(children: [
    Expanded(
      flex: 2,
      child: FilledButton(
        onPressed: onSave,
        style: FilledButton.styleFrom(
          backgroundColor: C.amb,
          foregroundColor: const Color(0xFF1A1205),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: const Text('保存する',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    ),
    if (onDelete != null) ...[
      const SizedBox(width: 10),
      Expanded(
        child: OutlinedButton(
          onPressed: onDelete,
          style: OutlinedButton.styleFrom(
            foregroundColor: C.neg,
            side: BorderSide(color: C.neg.withOpacity(.4)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('削除'),
        ),
      ),
    ],
  ]);
}

Widget calcLine(String label, int v, String unit) => Align(
      alignment: Alignment.centerRight,
      child: Text.rich(
        TextSpan(children: [
          TextSpan(
              text: '$label  ',
              style: const TextStyle(fontSize: 11, color: C.mut)),
          TextSpan(
            text: '${signed(v)}$unit',
            style: TextStyle(
                fontFamily: ledFont,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: signColor(v)),
          ),
        ]),
      ),
    );

/// スロット/パチンコ入力シート。onSave(entry) を呼ぶ（null は削除）。
class GameEntrySheet extends StatefulWidget {
  final EntryType type; // slot or pachi
  final DateTime date;
  final Entry? existing;
  final ValueChanged<Entry?> onSave;
  const GameEntrySheet({
    super.key,
    required this.type,
    required this.date,
    this.existing,
    required this.onSave,
  });

  @override
  State<GameEntrySheet> createState() => _GameEntrySheetState();
}

class _GameEntrySheetState extends State<GameEntrySheet> {
  late final TextEditingController iy, ry, ic, rc, ki, ten, memo;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    iy = TextEditingController(text: r == null ? '' : comma(r.iy));
    ry = TextEditingController(text: r == null ? '' : comma(r.ry));
    ic = TextEditingController(text: r == null ? '' : comma(r.ic));
    rc = TextEditingController(text: r == null ? '' : comma(r.rc));
    ki = TextEditingController(text: r?.ki ?? '');
    ten = TextEditingController(text: r?.ten ?? '');
    memo = TextEditingController(text: r?.memo ?? '');
    for (final c in [iy, ry, ic, rc]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [iy, ry, ic, rc, ki, ten, memo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final e = Entry(
      t: widget.type,
      iy: parseNum(iy),
      ry: parseNum(ry),
      ic: parseNum(ic),
      rc: parseNum(rc),
      ki: ki.text.trim(),
      ten: ten.text.trim(),
      memo: memo.text.trim(),
    );
    widget.onSave(e.isEmpty ? null : e);
    Navigator.of(context).pop();
  }

  Widget _numInput(String pl, TextEditingController c) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pl,
                style: const TextStyle(
                    fontSize: 10.5, color: C.mut, letterSpacing: 1)),
            const SizedBox(height: 3),
            TextField(
              controller: c,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontFamily: ledFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
              decoration: fieldDeco(hint: '0'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = widget.type;
    final ballLabel = t == EntryType.slot ? 'メダル（枚）' : '玉数（玉）';
    final netY = parseNum(ry) - parseNum(iy);
    final netC = parseNum(rc) - parseNum(ic);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            sheetHeader(widget.date, t),
            const SizedBox(height: 14),
            fieldLabel('金額（円）'),
            Row(children: [
              _numInput('投資', iy),
              const SizedBox(width: 8),
              _numInput('回収', ry),
            ]),
            const SizedBox(height: 7),
            calcLine('収支', netY, '円'),
            const SizedBox(height: 13),
            fieldLabel(ballLabel),
            Row(children: [
              _numInput('投資', ic),
              const SizedBox(width: 8),
              _numInput('回収', rc),
            ]),
            const SizedBox(height: 7),
            calcLine(t.diffLabel, netC, t.unit),
            const SizedBox(height: 13),
            fieldLabel('機種名（任意）'),
            TextField(
                controller: ki,
                decoration: fieldDeco(
                    hint: t == EntryType.slot
                        ? '例：マイジャグラーV'
                        : '例：エヴァ15')),
            const SizedBox(height: 13),
            fieldLabel('店名（任意）'),
            TextField(controller: ten, decoration: fieldDeco()),
            const SizedBox(height: 13),
            fieldLabel('メモ（任意）'),
            TextField(
                controller: memo, maxLines: 2, decoration: fieldDeco()),
            const SizedBox(height: 18),
            actionButtons(
              onSave: _save,
              onDelete: widget.existing == null
                  ? null
                  : () {
                      widget.onSave(null);
                      Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }
}

/// トレカ入力シート。名前・購入金額（単価）・個数・買取価格。
class TcgEntrySheet extends StatefulWidget {
  final DateTime date;
  final Entry? existing;
  final ValueChanged<Entry?> onSave;
  const TcgEntrySheet({
    super.key,
    required this.date,
    this.existing,
    required this.onSave,
  });

  @override
  State<TcgEntrySheet> createState() => _TcgEntrySheetState();
}

class _TcgEntrySheetState extends State<TcgEntrySheet> {
  late final TextEditingController name, up, ct, sp, memo;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    name = TextEditingController(text: r?.name ?? '');
    up = TextEditingController(text: r == null ? '' : comma(r.unitPrice));
    ct = TextEditingController(text: r == null ? '' : comma(r.count));
    sp = TextEditingController(text: r == null ? '' : comma(r.sellPrice));
    memo = TextEditingController(text: r?.memo ?? '');
    for (final c in [up, ct, sp]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [name, up, ct, sp, memo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final e = Entry(
      t: EntryType.tcg,
      name: name.text.trim(),
      unitPrice: parseNum(up),
      count: parseNum(ct),
      sellPrice: parseNum(sp),
      memo: memo.text.trim(),
    );
    widget.onSave(e.isEmpty ? null : e);
    Navigator.of(context).pop();
  }

  Widget _numInput(String pl, TextEditingController c, {String? unit}) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pl + (unit == null ? '' : '（$unit）'),
                style: const TextStyle(
                    fontSize: 10.5, color: C.mut, letterSpacing: 1)),
            const SizedBox(height: 3),
            TextField(
              controller: c,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontFamily: ledFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
              decoration: fieldDeco(hint: '0'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final invest = parseNum(up) * parseNum(ct);
    final net = parseNum(sp) - invest;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            sheetHeader(widget.date, EntryType.tcg),
            const SizedBox(height: 14),
            fieldLabel('名前（商品名）'),
            TextField(
                controller: name,
                decoration: fieldDeco(hint: '例：ポケカ151 BOX')),
            const SizedBox(height: 13),
            Row(children: [
              _numInput('購入金額', up, unit: '1パック/ボックス'),
              const SizedBox(width: 8),
              _numInput('個数', ct),
            ]),
            const SizedBox(height: 7),
            calcLine('投資合計', -invest, '円'),
            const SizedBox(height: 13),
            fieldLabel('買取価格（円）'),
            TextField(
              controller: sp,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontFamily: ledFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
              decoration: fieldDeco(hint: '0'),
            ),
            const SizedBox(height: 7),
            calcLine('収支', net, '円'),
            const SizedBox(height: 13),
            fieldLabel('メモ（任意）'),
            TextField(
                controller: memo, maxLines: 2, decoration: fieldDeco()),
            const SizedBox(height: 18),
            actionButtons(
              onSave: _save,
              onDelete: widget.existing == null
                  ? null
                  : () {
                      widget.onSave(null);
                      Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }
}

/// 公営競技（競馬/競艇/競輪）入力シート。投票額/払戻金で収支を算出。
class KoeiEntrySheet extends StatefulWidget {
  final DateTime date;
  final Entry? existing;
  final ValueChanged<Entry?> onSave;
  const KoeiEntrySheet({
    super.key,
    required this.date,
    this.existing,
    required this.onSave,
  });

  @override
  State<KoeiEntrySheet> createState() => _KoeiEntrySheetState();
}

class _KoeiEntrySheetState extends State<KoeiEntrySheet> {
  late RaceKind kind;
  late final TextEditingController iy, ry, ki, ten, memo;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    kind = r?.kind ?? RaceKind.keiba;
    iy = TextEditingController(text: r == null ? '' : comma(r.iy));
    ry = TextEditingController(text: r == null ? '' : comma(r.ry));
    ki = TextEditingController(text: r?.ki ?? '');
    ten = TextEditingController(text: r?.ten ?? '');
    memo = TextEditingController(text: r?.memo ?? '');
    for (final c in [iy, ry]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [iy, ry, ki, ten, memo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final e = Entry(
      t: EntryType.koei,
      kind: kind,
      iy: parseNum(iy),
      ry: parseNum(ry),
      ki: ki.text.trim(),
      ten: ten.text.trim(),
      memo: memo.text.trim(),
    );
    widget.onSave(e.isEmpty ? null : e);
    Navigator.of(context).pop();
  }

  Widget _numInput(String pl, TextEditingController c) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pl,
                style: const TextStyle(
                    fontSize: 10.5, color: C.mut, letterSpacing: 1)),
            const SizedBox(height: 3),
            TextField(
              controller: c,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontFamily: ledFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
              decoration: fieldDeco(hint: '0'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final net = parseNum(ry) - parseNum(iy);
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            sheetHeader(widget.date, EntryType.koei),
            const SizedBox(height: 14),
            fieldLabel('種目'),
            SegmentedButton<RaceKind>(
              segments: RaceKind.values
                  .map((k) => ButtonSegment(value: k, label: Text(k.label)))
                  .toList(),
              selected: {kind},
              onSelectionChanged: (s) => setState(() => kind = s.first),
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(
                    const TextStyle(fontSize: 13)),
                foregroundColor: WidgetStateProperty.resolveWith((st) =>
                    st.contains(WidgetState.selected)
                        ? const Color(0xFF0C0E12)
                        : C.txt),
                backgroundColor: WidgetStateProperty.resolveWith((st) =>
                    st.contains(WidgetState.selected) ? C.grn : C.panel2),
                side: const WidgetStatePropertyAll(
                    BorderSide(color: C.line)),
              ),
            ),
            const SizedBox(height: 14),
            fieldLabel('金額（円）'),
            Row(children: [
              _numInput('投票額', iy),
              const SizedBox(width: 8),
              _numInput('払戻金', ry),
            ]),
            const SizedBox(height: 7),
            calcLine('収支', net, '円'),
            const SizedBox(height: 13),
            fieldLabel('レース名（任意）'),
            TextField(
                controller: ki,
                decoration: fieldDeco(hint: '例：日本ダービー')),
            const SizedBox(height: 13),
            fieldLabel('場名（任意）'),
            TextField(
                controller: ten,
                decoration: fieldDeco(hint: '例：東京競馬場')),
            const SizedBox(height: 13),
            fieldLabel('メモ（任意）'),
            TextField(
                controller: memo, maxLines: 2, decoration: fieldDeco()),
            const SizedBox(height: 18),
            actionButtons(
              onSave: _save,
              onDelete: widget.existing == null
                  ? null
                  : () {
                      widget.onSave(null);
                      Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }
}
