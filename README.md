# スロット収支帳（slot_ledger）

完全ローカルで動く収支管理Androidアプリ（スロット・パチンコ・公営競技・トレカ対応）。通信なし・アカウントなし。

## 構成（3層）

| 層 | 実装 |
|---|---|
| フロント | Flutter UI（`lib/screens/`, `lib/widgets/`） |
| バック | `lib/repo.dart` + `lib/services/`（集計ロジック・永続化制御） |
| DB | アプリ専用領域のJSONファイル `slot_ledger.json`（アトミック書き込み） |

- アプリ名: **スロット収支帳**（`android_overlay/.../AndroidManifest.xml` の label）
- アイコン: 赤7+緑プラスのLED風（アダプティブアイコン対応、`icon/icon_1024.png` がマスター）

## ビルド手順（Windows）

前提: Flutter SDK + Android SDK が入っていること（WordBookをビルドできた環境ならそのままでOK）

```
setup.bat をダブルクリック（または PowerShell から実行）
```

やっていること:
1. `flutter create` でプロジェクト雛形を生成（`app/`）
2. `lib/` `pubspec.yaml` `assets/` `android_overlay/` を上書きコピー
3. `flutter pub get` → `flutter build apk --release`

成果物: `app\build\app\outputs\flutter-apk\app-release.apk`

WSL/Linux/macOSなら `./setup.sh`。

## 端末へのインストール

```
adb install -r app\build\app\outputs\flutter-apk\app-release.apk
```

またはAPKをS25 Ultraに転送して直接タップ（提供元不明アプリの許可が必要）。
サイズを絞るなら `flutter build apk --release --split-per-abi` で
`app-arm64-v8a-release.apk` を使う。

## 機能

- **4種別対応**: 日付タップ → ＋スロット / ＋パチンコ / ＋公営競技 / ＋トレカ（1日に複数記録OK）
- スロット: 投資/回収（円・メダル）→ 収支・**差枚** 自動計算
- パチンコ: 投資/回収（円・玉）→ 収支・**差玉** 自動計算
- 公営競技: **競馬/競艇/競輪**を種目選択。投票額/払戻金 → 収支 自動計算
- トレカ: 名前・購入金額（1パック/ボックス）・個数・買取価格 → **買取−(単価×個数)** で収支算入
- **カレンダーは左右スワイプで月移動**（左=翌月 / 右=前月）。「今日」ボタンで当月へ
- 月間・年間: **全種別の合計収支** + 種別内訳（スロ/パチ/公営/トレカ）/ 差枚 / 差玉 / 勝率 / 稼働 / 最大勝ち負け / 投資・回収・回収率
- 年間タブ: 月別バーグラフ（タップでその月へ）+ 機種別ランキング + 公営競技 種目別 + トレカ別ランキング
- JSONバックアップ（クリップボード経由）。**旧形式（Web版含む）のJSONも取り込み時に自動変換**


## データの場所

`/data/data/com.tkg.slot_ledger/app_flutter/slot_ledger.json`
（データタブにフルパス表示あり。`adb shell run-as com.tkg.slot_ledger` で取り出し可能）

## 依存

`path_provider` のみ（+同梱フォント Chakra Petch / OFLライセンス）。
ネイティブプラグインを最小にしてビルド事故を減らしている。
