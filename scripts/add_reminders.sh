#!/bin/bash
# add_reminders.sh — bulk-create Apple Reminders from a CSV/TSV file.
#
# Row format (tab- or comma-separated, 4 columns; cols 1-3 required, 4th optional):
#   list, title, due, alarm
# - empty list  -> REMINDER_LIST_DEFAULT from config
# - empty alarm -> ALARM_TIME_DEFAULT on the due date
# Dates accept remindctl notation: "YYYY-MM-DD HH:mm", "today", "tomorrow", ...
#
# Usage:
#   ./scripts/add_reminders.sh tasks.tsv
#   ./scripts/add_reminders.sh -            # read from stdin
#
# Example (tasks.tsv):
#   ,task A,2026-11-28 20:00,
#   Tasks,task B,2026-11-29 22:00,2026-11-29 07:00
#
# Requires: brew install steipete/tap/remindctl (with Full access granted)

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
