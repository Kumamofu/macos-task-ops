#!/bin/bash
# calendar_next_week.sh — list Calendar.app events for the next N days.
#
# Trusted calendar names come from config (see config.sh.example).
# The point is to filter out unused calendars and subscription-feed noise.
#
# Usage:
#   ./calendar_next_week.sh                  # config defaults (days + calendars)
#   ./calendar_next_week.sh 14               # next 14 days
#   ./calendar_next_week.sh 7 "A,B"          # override calendar names (comma-separated)
#
# Requires: macOS, Calendar.app, osascript (grant Calendar permission on first run)

set -euo pipefail
. "$(dirname "$0")/_config.sh"

DAYS="${1:-$CALENDAR_DAYS_DEFAULT}"
CALENDARS="${2:-$TRUSTED_CALENDARS}"

osascript - "$DAYS" "$CALENDARS" <<'APPLESCRIPT'
on run argv
	set dayCount to (item 1 of argv) as integer
	set calNames to paragraphs of (do shell script "echo " & quoted form of (item 2 of argv) & " | tr ',' '\\n'")
	-- Calendar.app must be running: Apple Events to a cold Calendar silently
	-- fail (-600) and the old try-block turned that into "(no events)", which
	-- made nightly notes claim "no plans" when the real answer was unknown.
	do shell script "pgrep -x Calendar || open -g -a Calendar; sleep 3"
	set d1 to current date
	set d2 to d1 + dayCount * days
	set outText to ""
	set errText to ""
	tell application "Calendar"
		repeat with calName in calNames
			try
				set c to first calendar whose name is (calName as string)
				set evs to (every event of c whose start date >= d1 and start date < d2)
				repeat with e in evs
					set outText to outText & (name of c) & " || " & (start date of e as string) & " || " & (summary of e) & linefeed
				end repeat
			on error errMsg
				set errText to errText & (calName as string) & " ERROR: " & errMsg & linefeed
			end try
		end repeat
	end tell
	if errText is not "" then return "READ-FAILED" & linefeed & errText
	if outText is "" then return "(no events in trusted calendars — verified readable)"
	return outText
end run
APPLESCRIPT
