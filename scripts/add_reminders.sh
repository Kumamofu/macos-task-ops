#!/bin/bash
# add_reminders.sh — TSV/CSVファイルからAppleリマインダーを一括登録する。
#
# 各行のフォーマット (タブ or カンマ区切り, 4列。1-3列目は必須、4列目は空けて可):
#   リスト名, タイトル, 期限(due), アラーム時刻(alarm)
# - リスト名が空 -> config の REMINDER_LIST_DEFAULT
# - アラームが空 -> 期限日の ALARM_TIME_DEFAULT
# 日付は "YYYY-MM-DD HH:mm" / "today" / "tomorrow" 等 remindctl 記法。
#
# 使い方:
#   ./scripts/add_reminders.sh tasks.tsv
#   ./scripts/add_reminders.sh -            # stdinから
#
# 例 (tasks.tsv):
#   ,タスクA,2026-11-28 20:00,
#   Tasks,タスクB,2026-11-29 22:00,2026-11-29 07:00
#
# 依存: brew install steipete/tap/remindctl (Full access 許可済みであること)

set -euo pipefail
. "$(dirname "$0")/_config.sh"

INPUT="${1:?usage: add_reminders.sh <tasks.tsv | ->}"

if [ "$INPUT" = "-" ]; then
  DATA="$(cat)"
else
  DATA="$(cat "$INPUT")"
fi

while IFS=',	' read -r LIST TITLE DUE ALARM; do
  [ -z "${TITLE// /}" ] && continue
  case "$LIST" in \#*) continue ;; esac
  [ -z "${LIST// /}" ] && LIST="$REMINDER_LIST_DEFAULT"
  if [ -z "${ALARM// /}" ]; then
    DUE_DAY="$(echo "$DUE" | awk '{print $1}' | tr -d ' ')"
    ALARM="$DUE_DAY $ALARM_TIME_DEFAULT"
  fi
  remindctl list "$LIST" --create >/dev/null 2>&1 || true
  remindctl add --list "$LIST" --title "$TITLE" --due "$DUE" --alarm "$ALARM"
done <<< "$DATA"
