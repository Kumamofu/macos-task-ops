"""Capture — one-line Reminders capture with zero commands.

Double-click capture.app (or run this file): type, pick a list, Enter.
Captures go to your interest lists dateless (personal-task-ops rule);
the optional ⏰ sets an absolute JST alarm (`YYYY-MM-DD HH:mm` under the hood).

Design goals: instant, keyboard-only (Enter=add, Cmd+1..5=list switch),
works offline, no accounts — shells out to `remindctl`.
"""

from __future__ import annotations

import datetime as dt
import json
import os
import subprocess
import sys
import tkinter as tk
from tkinter import ttk

REMINDCTL = os.environ.get("REMINDCTL", "/opt/homebrew/bin/remindctl")
STATE_PATH = os.path.expanduser("~/.capture_gui.json")
FALLBACK_LISTS = ["Reminders", "Video", "Game", "Tsundoku", "Study", "Coding"]


def load_lists() -> list[str]:
    try:
        out = subprocess.run([REMINDCTL, "list"], capture_output=True, text=True, timeout=15)
        names = [ln.split(" — ")[0].strip() for ln in out.stdout.splitlines() if " — " in ln]
        return names or FALLBACK_LISTS
    except Exception:
        return FALLBACK_LISTS


class CaptureGUI:
    def __init__(self, root: tk.Tk):
        self.root = root
        self.state = self._load_state()
        root.title("Capture")
        root.geometry("560x360")
        root.attributes("-topmost", True)

        frm = ttk.Frame(root, padding=12)
        frm.grid(sticky="nsew")
        root.columnconfigure(0, weight=1)
        root.rowconfigure(0, weight=1)
        frm.columnconfigure(0, weight=1)

        self.text = ttk.Entry(frm, font=("Hiragino Sans", 18))
        self.text.grid(row=0, column=0, sticky="ew")
        self.text.focus_set()

        row = ttk.Frame(frm)
        row.grid(row=1, column=0, sticky="ew", pady=(8, 0))
        ttk.Label(row, text="保存先:").grid(row=0, column=0)
        self.lists = load_lists()
        self.list_var = tk.StringVar(value=self.state.get("list", "Reminders"))
        if self.list_var.get() not in self.lists:
            self.list_var.set(self.lists[0] if self.lists else "Reminders")
        box = ttk.Combobox(row, textvariable=self.list_var, values=self.lists,
                           state="readonly", width=14)
        box.grid(row=0, column=1, padx=4)

        self.alarm_var = tk.BooleanVar(value=False)
        ttk.Checkbutton(row, text="⏰ 今夜", variable=self.alarm_var).grid(row=0, column=2, padx=(10, 2))
        self.time_var = tk.StringVar(value="20:00")
        ttk.Entry(row, textvariable=self.time_var, width=6).grid(row=0, column=3)

        self.add_btn = ttk.Button(row, text="追加 (Enter)", command=self.add)
        self.add_btn.grid(row=0, column=4, padx=(12, 0))
        ttk.Button(row, text="リマインダーを開く", command=self._open_app).grid(row=0, column=5, padx=6)

        self.count_var = tk.StringVar(value="今日 0 件")
        ttk.Label(frm, textvariable=self.count_var, foreground="#0a6").grid(
            row=2, column=0, sticky="w", pady=(6, 2))

        self.log = tk.Text(frm, height=12, state="disabled", font=("Hiragino Sans", 12),
                           background="#111", foreground="#ddd")
        self.log.grid(row=3, column=0, sticky="nsew", pady=(4, 0))
        frm.rowconfigure(3, weight=1)

        self.added = 0
        self.text.bind("<Return>", lambda e: self.add())
        for i, name in enumerate(self.lists[:5]):
            self.text.bind(f"<Command-Key-{i + 1}>", lambda e, n=name: self.list_var.set(n))
        root.bind("<Escape>", lambda e: root.destroy())

    # ---- actions ------------------------------------------------------
    def add(self) -> None:
        title = self.text.get().strip()
        if not title:
            return
        cmd = [REMINDCTL, "add", title, "-l", self.list_var.get()]
        if self.alarm_var.get():
            now = dt.datetime.now()
            hh, mm = (self.time_var.get().replace("：", ":").split(":") + ["0"])[:2]
            when = now.replace(hour=int(hh), minute=int(mm), second=0, microsecond=0)
            if when <= now:
                when += dt.timedelta(days=1)
            cmd += ["-a", when.strftime("%Y-%m-%d %H:%M")]
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=20)
            ok = r.returncode == 0
            detail = (r.stdout or r.stderr).strip().splitlines()
            self.log_line(("✓ " if ok else "✗ ") + title + f"  → {self.list_var.get()}"
                          + ("  ⏰" + self.time_var.get() if self.alarm_var.get() else "")
                          + ("" if ok else f"\n   {detail[-1] if detail else ''}"))
            if ok:
                self.added += 1
                self.count_var.set(f"今日 {self.added} 件")
                self.state["list"] = self.list_var.get()
                self._save_state()
                self.text.delete(0, "end")
        except Exception as exc:
            self.log_line(f"✗ {title}  ({exc})")

    def _open_app(self) -> None:
        subprocess.Popen(["open", "-a", "Reminders"])

    def log_line(self, line: str) -> None:
        stamp = dt.datetime.now().strftime("%H:%M")
        self.log.config(state="normal")
        self.log.insert("end", f"{stamp}  {line}\n")
        self.log.see("end")
        self.log.config(state="disabled")

    # ---- state --------------------------------------------------------
    def _load_state(self) -> dict:
        try:
            with open(STATE_PATH, encoding="utf-8") as f:
                return json.load(f)
        except Exception:
            return {}

    def _save_state(self) -> None:
        try:
            with open(STATE_PATH, "w", encoding="utf-8") as f:
                json.dump(self.state, f, ensure_ascii=False)
        except Exception:
            pass


def main() -> int:
    root = tk.Tk()
    CaptureGUI(root)
    if "--verify" in sys.argv:
        root.update_idletasks()
        root.destroy()
        print("GUI-OK")
        return 0
    root.mainloop()
    return 0


if __name__ == "__main__":
    sys.exit(main())
