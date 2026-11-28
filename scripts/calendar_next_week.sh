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
	if outText is "" then return "(no events)"
	return outText
end run
APPLESCRIPT
