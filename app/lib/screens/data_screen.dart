import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../repo.dart';
import '../theme.dart';

class DataScreen extends StatelessWidget {
  final Repo repo;
  final VoidCallback onDataChanged;
  const DataScreen(
      {super.key, required this.repo, required this.onDataChanged});

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _export(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: repo.exportJson()));
    if (context.mounted) {
      _snack(context, 'JSONをクリップボードにコピーした（${repo.data.length}件）');
    }
  }

  Future<void> _import(BuildContext context) async {
    final clip = await Clipboard.getData('text/plain');
    final text = clip?.text ?? '';
    if (text.trim().isEmpty) {
      if (context.mounted) _snack(context, 'クリップボードが空。JSONをコピーしてから実行して');
      return;
    }
    final n = await repo.importJson(text);
    if (!context.mounted) return;
    if (n < 0) {
      _snack(context, 'JSONの形式が正しくない');
    } else {
      onDataChanged();
      _snack(context, '$n件取り込んだ');
    }
  }

  Future<void> _wipe(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.panel,
        title: const Text('全データを削除'),
        content: const Text('すべての記録を削除する。元に戻せない。実行する？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('やめる')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('削除する',
                  style: TextStyle(color: C.neg))),
        ],
      ),
    );
    if (ok == true) {
      await repo.wipe();
      onDataChanged();
      if (context.mounted) _snack(context, '削除した');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card('バックアップ', [
          const Text(
            '記録をJSONとしてクリップボード経由で書き出し・取り込みできる。'
            'Web版（HTMLアプリ）の書き出しデータもそのまま取り込み可能。',
            style: TextStyle(fontSize: 12.5, color: C.mut),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => _export(context),
            style: FilledButton.styleFrom(
                backgroundColor: C.amb,
                foregroundColor: const Color(0xFF1A1205)),
            child: const Text('クリップボードへ書き出す'),
          ),
          OutlinedButton(
            onPressed: () => _import(context),
            style: OutlinedButton.styleFrom(
                foregroundColor: C.txt,
                side: const BorderSide(color: C.line)),
            child: const Text('クリップボードから取り込む'),
          ),
          const SizedBox(height: 8),
          Text('記録 ${repo.data.length}日分',
              style: const TextStyle(fontSize: 11.5, color: C.mut)),
        ]),
        const SizedBox(height: 14),
        _card('DBファイル', [
          FutureBuilder<String>(
            future: repo.storage.filePath(),
            builder: (ctx, snap) => SelectableText(
              snap.data ?? '...',
              style: const TextStyle(
                  fontSize: 11.5, color: C.mut, fontFamily: 'monospace'),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'アプリ専用領域のJSONファイルに自動保存される。'
            'adb（run-as）でも取り出せる。',
            style: TextStyle(fontSize: 11.5, color: C.mut),
          ),
        ]),
        const SizedBox(height: 14),
        _card('記録の消去', [
          OutlinedButton(
            onPressed: () => _wipe(context),
            style: OutlinedButton.styleFrom(
                foregroundColor: C.neg,
                side: BorderSide(color: C.neg.withOpacity(.4))),
            child: const Text('全データを削除'),
          ),
        ]),
        const SizedBox(height: 14),
        _card('使い方', [
          const Text(
            'カレンダーの日付をタップ → ＋スロット / ＋パチンコ / ＋公営競技 / ＋トレカ から記録を追加。'
            '1日に複数の記録を持てる。スロット・パチンコは投資/回収から収支と差枚/差玉を、'
            '公営競技（競馬・競艇・競輪）は投票額/払戻金から収支を、'
            'トレカは「買取価格 −（購入金額×個数）」で収支を自動計算する。'
            'カレンダーは左右スワイプで月移動。月間・年間パネルの大きい数字は全種別の合計収支。',
            style: TextStyle(fontSize: 12.5, color: C.mut),
          ),
        ]),
      ],
    );
  }

  Widget _card(String title, List<Widget> children) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: C.panel,
          border: Border.all(color: C.line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      );
}
