# 🌸 Botaniagent

[English](README.md) · [Türkçe](README.tr.md)

![The mascot watering its flower, having coffee, dancing, reading and waking up](docs/hero.gif)

**A tiny pixel creature lives on your desktop. It waters a flower while you work, sulks when you ignore it,
and quietly hands your questions to [Claude Code](https://claude.com/claude-code).**

It naps, drinks coffee, reads books and dances to whatever you're playing. It wears a witch hat in October and a
beanie in January. It has opinions about Mondays. And it does real work too: it chats through Claude Code, keeps
your to-dos and reminders, and runs focus rounds with you, for KDE Plasma 6.

> **Unofficial.** This is a personal hobby project. It is not affiliated with or endorsed by Anthropic.
> "Claude" is a trademark of Anthropic.

## Spend a day with it

| | |
|---|---|
| Morning | *"Coffee first. Then the world."* |
| Poked | *"Don't count my legs. I'm self-conscious."* |
| Focus round | *"Put the phone down. I can see you. Sort of."* |
| Break | *"You earned this one."* |
| Petted | *"Is that affection or are you cleaning the screen?"* |
| Monday | *"We'll survive Monday together."* |
| Late at night | *"Decisions made at this hour don't count."* |
| Woken from a nap | *"I wasn't asleep. I was resting my eyes."* |

Hundreds of lines like these, in English and Turkish, and it reacts to the time of day, the day of the week,
what you're listening to and how long you've been away. (There is also a secret key combo in the chat. It hints at it
now and then.)

## A garden that grows while you work

Every flower you grow is one of **38 invented species**, each with a meaning. Flowers that grew while music played,
during a focus round or after dark turn out differently, and a few are rare.

![The flower album, in English](docs/album.png)

*Shy Lantern: love too shy to say its name. Doorstep Grass: the loyalty of those who wait by the door.
Breath Rose: moments that are brief but real. Midnight Letter: words not yet sent.
Comet Grass: a moment that will hardly come again. Forty-Year Friend: a friendship that lasts.*

## Dress-up

New outfits unlock as the garden grows, and the seasons change what it wears on its own.

![Spring, summer, autumn, Halloween, winter and New Year outfits, plus rewards like a bow tie, glasses, hat, crown, sunglasses and halo](docs/outfits.png)

## And it actually helps

<p align="center"><img src="docs/chat.png" width="420" alt="The chat tab: Claude Code on your desktop, with the mascot waiting for your first message"></p>

![Focus timer, to-dos, reminders and the mascot tab](docs/tabs.png)

- **Chat** with Claude Code from the desktop. Ask it to add a reminder or a to-do and it does.
- **To-dos** that the mascot gently nags you about, and **reminders** you write in plain words:
  `tomorrow 7pm call mom`, `every Monday 9am standup`, `every month on the 15th 10:00 rent`.
- **Focus timer** (pomodoro) with a weekly chart, streaks and achievements, plus small tips on your breaks.
- Backup and restore, chat export, a shareable garden card (PNG), update notice, and a built-in diagnostics report.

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
Then right-click the desktop → *Add Widgets* → **Botaniagent**. On first start it introduces itself and lets you pick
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
