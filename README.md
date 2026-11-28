# macos-task-ops

macOS のリマインダー / カレンダーをスクリプトで運用するための小さなツール集。AIエージェント (Hermes Agent など) との週次タスク運用を想定しているが、もちろん人間が手動で使ってもいい。

## スクリプト

| script | 用途 |
|---|---|
| `scripts/calendar_next_week.sh [日数] [ｶﾚﾝﾀﾞｰ名,...]` | Calendar.app の今後N日の予定を一覧化。**configで指定した「信頼カレンダー」だけ**を表示し、購読フィードなどのノイズを除外する |
| `scripts/add_reminders.sh <tasks.tsv>` | TSV（リスト, タイトル, 期限, アラーム）から Apple リマインダーを一括登録。iCloud 経由で iPhone にも通知が飛ぶ |

## セットアップ

```bash
brew install steipete/tap/remindctl
remindctl authorize          # リマインダーのFull accessを許可
cp config.sh.example config.sh   # 自分のカレンダー名・リスト名に書き換える
# (設定を他所に置きたい場合: ~/.config/macos-task-ops/config.sh でも可)
# カレンダーは システム設定 > プライバシーとセキュリティ > カレンダー を許可
```

設定の探索順: 環境変数 `TASK_OPS_CONFIG` > `~/.config/macos-task-ops/config.sh` > `<repo>/config.sh`

## TSV 形式 (add_reminders.sh)

```tsv
# tasks.tsv — リスト名とアラームは空欄可 (configの既定値が使われる)
,タスクA,2026-11-28 20:00,
Tasks,タスクB,2026-11-29 22:00,2026-11-29 07:00
```

```bash
./scripts/add_reminders.sh tasks.tsv
```

アラームを空欄にすると「期限当日の ALARM_TIME_DEFAULT (既定 07:00)」に通知が飛ぶ。毎朝リマインド運用が1列少なく書ける。

## 運用パターンの例

1 週間分のタスクを TSV で1枚用意 → `add_reminders.sh` で流し込むと、毎朝指定時刻に iPhone へ通知が飛ぶ。AIエージェントに「カレンダーの空き時間を見て TSV を作らせる」運用が楽。

## 注意点

- `--due` と `--alarm` は別フィールド。実際にスマホへ通知が飛ぶのは `--alarm` の時刻
- カレンダーの「信頼する名前」は人それぞれ。自分の予定が入っているカレンダーだけを `TRUSTED_CALENDARS` に列挙すること
