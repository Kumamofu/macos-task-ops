# macos-task-ops 共通: 設定ローダー。各スクリプト先頭で source する。
# 探索順: $TASK_OPS_CONFIG > ~/.config/macos-task-ops/config.sh > <repo>/config.sh
_PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for _cfg in "${TASK_OPS_CONFIG:-}" "$HOME/.config/macos-task-ops/config.sh" "$_PROJECT_DIR/config.sh"; do
  [ -n "$_cfg" ] && [ -f "$_cfg" ] && { . "$_cfg"; break; }
done
unset _cfg _PROJECT_DIR

# 既定値 (config が何も設定しなかった場合のフォールバック)
: "${TRUSTED_CALENDARS:=Personal,Work}"
: "${CALENDAR_DAYS_DEFAULT:=7}"
: "${REMINDER_LIST_DEFAULT:=Tasks}"
: "${ALARM_TIME_DEFAULT:=07:00}"
