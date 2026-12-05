# 🌸 Botaniagent

[English](README.md) · [Türkçe](README.tr.md)

![Botaniagent's mascot with a flower garden](docs/hero.png)

A cute desktop companion for [Claude Code](https://claude.com/claude-code) on KDE Plasma 6. It sits on your desktop
as a small pixel mascot, chats through Claude Code, keeps your to-dos and reminders, runs pomodoro-style focus
rounds with you, and grows a little garden of (fictional) flowers while you work.
Every flower becomes one of 38 invented species; the album's encyclopedia shows them all with their meanings.
The interface and the mascot's lines come in **English and Turkish** (Settings → Language).

> **Unofficial.** This is a personal hobby project. It is not affiliated with or endorsed by Anthropic.
> "Claude" is a trademark of Anthropic.

## What it does
- **Chat** with Claude Code from the desktop; ask it to add a reminder or a to-do and it does.
- **To-dos** and **reminders** (plain text in both languages: `tomorrow 7pm call mom`, `every Monday 9am standup`,
  `every month on the 15th 10:00 rent`), with desktop notifications.
- **Focus timer** (pomodoro) with a weekly chart, streaks and achievements.
- **Flower garden** that grows while you work, a **mascot** with moods, seasonal outfits, music dancing and many lines.
- Backup / restore, chat export, garden card (PNG), update notice, and a built-in diagnostics report.

![Focus timer, to-dos, reminders and the mascot tab](docs/tabs.png)

## Requirements
- KDE Plasma 6 (Wayland or X11) and `kpackagetool6`
- Python 3 and Qt 6 (`/usr/lib/qt6/bin/qml`)
- [Claude Code](https://claude.com/claude-code), installed and signed in (`claude`)
- Optional, for specific features: `kdialog` (file dialogs: backup, chat export), `pw-play` (sounds),
  `pactl` (mascot dances to music from any app), `curl` (update check), `xdg-open` (opening links),
  `busctl` (song info from browsers)

Settings → *Tools and diagnostics* tells you which of these are missing.

## Install
```bash
git clone https://github.com/tmssmt0/botaniagent.git botaniagent
cd botaniagent
./install.sh
```
Then right-click the desktop → *Add Widgets* → **Botaniagent**. On first start it greets you and lets you pick
a language, a name for the mascot and what to call you. To update, run `./install.sh` again; to remove it,
run `./uninstall.sh`.

The first time, run `claude` once in a terminal and sign in.

## Something wrong?
Run the setup check in a terminal:
```bash
botaniagent-tani deneme
```
Or open Settings → *Report a bug*: it copies a short diagnostics report (versions, missing tools, recent errors;
no personal data) and opens the issue form. Nothing is sent automatically.

## Settings
The **Settings** tab lets you change the language, color theme (five presets plus a Halloween one), card opacity,
corner radius, sounds and volume, a custom sound file, which apps the mascot dances to, and which notifications
you receive.

## ⚠️ Security
The chat starts an agent through `claude -p` that can run commands and tools **on your computer**.
Every tool call passes through an approval gate (`botaniagent-onay`): banking and payment sites and sensitive
folders (password stores, SSH keys, and similar) are blocked, and actions such as sending or deleting ask for
your permission in a confirmation window.
This protection is not perfect. Read what you approve, review the code, and judge the risks yourself.
You use it at your own risk (see LICENSE).

## About this project
Most of the code was written with AI assistance (Claude Code) and directed, reviewed and tested by its author.
Treat it like any hobby software: read what it does before you trust it, especially the chat, which can run tools on your
computer. Please report security problems privately (see [SECURITY.md](SECURITY.md)).

## Contributing and tests
See [CONTRIBUTING.md](CONTRIBUTING.md). Code identifiers and comments are mostly Turkish (the project started as a
personal widget); everything the user sees is translated.
```bash
python3 tests/birim.py          # QML component tests
python3 tests/arka_uc_dene.py   # backend scripts
```

## License
MIT
