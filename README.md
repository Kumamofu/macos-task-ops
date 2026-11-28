# macos-task-ops

A tiny toolkit for running macOS Reminders / Calendar from scripts. Built for weekly task-review workflows with AI agents (e.g. Hermes Agent), but perfectly usable by hand.

## Scripts

| Script | Purpose |
|---|---|
| `scripts/calendar_next_week.sh [days] [calendar names]` | List upcoming Calendar.app events for the next N days. Shows **only the "trusted" calendars from your config**, filtering out subscription-feed noise |
| `scripts/add_reminders.sh <tasks.tsv>` | Bulk-create Apple Reminders from a TSV (list, title, due, alarm). Notifications reach your iPhone via iCloud |

## Setup

```bash
brew install steipete/tap/remindctl
remindctl authorize          # grant Full access to Reminders
cp config.sh.example config.sh   # set your own calendar / list names
# (alternative location: ~/.config/macos-task-ops/config.sh)
# allow Calendar access in System Settings > Privacy & Security > Calendar
```

Config lookup order: `$TASK_OPS_CONFIG` > `~/.config/macos-task-ops/config.sh` > `<repo>/config.sh`

## TSV format (add_reminders.sh)

```tsv
# tasks.tsv — list and alarm columns may be empty (config defaults apply)
,task A,2026-11-28 20:00,
Tasks,task B,2026-11-29 22:00,2026-11-29 07:00
```

```bash
./scripts/add_reminders.sh tasks.tsv
```

An empty alarm column falls back to `ALARM_TIME_DEFAULT` (07:00) on the due date — a one-less-column way to get daily morning reminders.

## Suggested workflow

Keep one TSV per week, feed it to `add_reminders.sh`, and get a morning ping on your phone for every task. Works especially well when an AI agent drafts the TSV after reading the free slots in your Calendar.

## Gotchas

- `--due` and `--alarm` are separate fields; the phone notification fires at `--alarm` time
- "Trusted" calendar names are personal — list only calendars that hold your real commitments in `TRUSTED_CALENDARS`, never your subscription feeds

---

<sub>*This repository is human-directed, but the README, code comments and some commit messages may well have been drafted by the resident AI assistant. Any remaining typos are authentically human.* 🤖</sub>
