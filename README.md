# macos-task-ops

Scripts for managing macOS Reminders and Calendar from the command line.

## Scripts

| Script | Purpose |
|---|---|
| `scripts/calendar_next_week.sh [days] [calendar names]` | List upcoming Calendar.app events, restricted to the trusted calendars set in config |
| `scripts/add_reminders.sh <tasks.tsv>` | Bulk-create Apple Reminders from a TSV (list, title, due, alarm) |

## Setup

```bash
brew install steipete/tap/remindctl
remindctl authorize
cp config.sh.example config.sh   # set your calendar and list names
```

Allow Calendar access in System Settings > Privacy & Security > Calendar.

Config lookup order: `$TASK_OPS_CONFIG` > `~/.config/macos-task-ops/config.sh` > `<repo>/config.sh`

## TSV format

Four columns: `list, title, due, alarm`. The list and alarm columns may be empty; config defaults apply. An empty alarm defaults to `ALARM_TIME_DEFAULT` (07:00) on the due date.

```tsv
,task A,2026-11-28 20:00,
Tasks,task B,2026-11-29 22:00,2026-11-29 07:00
```

```bash
./scripts/add_reminders.sh tasks.tsv
```

## Notes

- Phone notifications fire at `--alarm` time, not `--due`.
- `TRUSTED_CALENDARS` should list only calendars holding your real commitments.

<sub>*Some of this documentation was written by an AI assistant.*</sub>

## capture_gui.py — one-line Reminders capture (GUI)

Double-click `capture.app` (installed to ~/Applications). Type → pick list →
Enter. Dateless captures to interest lists per the task-ops rule; ⏰ 今夜 adds an
absolute JST alarm (`remindctl add -a "YYYY-MM-DD HH:MM"`). Enter=add, Esc=quit,
Cmd+1..5 switches the first five lists. Build: `pyinstaller --windowed --name
capture scripts/capture_gui.py`.

Pitfall: `remindctl delete` takes ID prefixes, not list indexes (`-l` is not
accepted); get IDs via `remindctl list <List> --json`.
