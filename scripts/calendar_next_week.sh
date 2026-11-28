#!/bin/bash
# calendar_next_week.sh — macOS Calendar.app の予定を今後N日分だけ一覧化する。
#
# 予定として信頼するカレンダー名は config で管理する (config.sh.example 参照)。
# 未使用カレンダーや購読フィードのノイズを既定で除外するのが目的。
#
# 使い方:
#   ./calendar_next_week.sh                  # configの既定日数・既定カレンダー
#   ./calendar_next_week.sh 14               # 今後14日分
#   ./calendar_next_week.sh 7 "A,B"          # カレンダー名を一時上書き (カンマ区切り)
#
# 依存: macOS, Calendar.app, osascript (初回にカレンダー権限の許可が必要)

set -euo pipefail
. "$(dirname "$0")/_config.sh"

DAYS="${1:-$CALENDAR_DAYS_DEFAULT}"
CALENDARS="${2:-$TRUSTED_CALENDARS}"

osascript - "$DAYS" "$CALENDARS" <<'APPLESCRIPT'
on run argv
	set dayCount to (item 1 of argv) as integer
	set calNames to paragraphs of (do shell script "echo " & quoted form of (item 2 of argv) & " | tr ',' '\\n'")
	set d1 to current date
	set d2 to d1 + dayCount * days
	set outText to ""
	tell application "Calendar"
		repeat with calName in calNames
			try
				set c to first calendar whose name is (calName as string)
				set evs to (every event of c whose start date >= d1 and start date < d2)
				repeat with e in evs
					set outText to outText & (name of c) & " || " & (start date of e as string) & " || " & (summary of e) & linefeed
				end repeat
			end try
		end repeat
	end tell
	if outText is "" then return "（予定なし）"
	return outText
end run
APPLESCRIPT
