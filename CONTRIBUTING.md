# Contributing to Botaniagent

Thanks for helping! This is a hobby project, so keep it friendly and small. Code identifiers and comments are
mostly in Turkish (the project started as a personal widget); user-visible text goes through the translation layer.

## Run the tests
```bash
python3 tests/birim.py          # QML component tests (needs Qt 6: /usr/lib/qt6/bin/qmltestrunner)
python3 tests/arka_uc_dene.py   # backend scripts
```
Both must pass before you open a pull request. `birim.py` copies the QML files to a temp folder, so you can run it
without installing the widget.

## How text works
- Source text in the QML files is **Turkish**, wrapped in `Dil.t("...")` or `Dil.f("...{n}...", {n: 3})`.
- `plasmoid/contents/ui/dil_en.js` maps the Turkish text to English. A missing key falls back to Turkish.
  Plurals: `{n|one|many}`. If the same Turkish text needs two different English phrases, add `#context` to the
  source (`Dil.t("Kapat#dialog")`); the part after `#` is never shown.
- The mascot's lines live in `sozler.js` (Turkish) and `sozler_en.js` (English). Each list has the same name in both files;
  a list missing in English falls back to Turkish. Placeholders such as `{sahip}` (your name), `{isim}` (mascot name) and
  `{gun}` (day count) are filled in at runtime.
- Flower species: `turler.js` and `turler_en.js` (same ids). Never change an existing `id`; collected flowers refer to it.

## Add lines or flowers
1. Add the lines to the right list in `sozler.js` **and** `sozler_en.js`. Keep each line short (about 90 characters at most).
2. Avoid flower words in general lines (çiçek, bahçe, tohum...). Lines that mention flowers are treated as flower talk and
   filtered out of unrelated groups.
3. New lists need a place in `MascotLife.qml` (`greet`, search for `groups.push`) and in `tests/birim/tst_canli.qml`
   (the `listeler` array that separates ordinary lines from flower lines).
4. Run the tests.

## Add a language
Right now two languages are wired in by hand (`tr`, `en`). A third one takes these steps:
1. Copy `sozler_en.js` to `sozler_xx.js`, `dil_en.js` to `dil_xx.js` and `turler_en.js` to `turler_xx.js`, then translate.
   Translate naturally rather than word for word; the English files are a good model for tone.
2. In `Dil.qml`: import the new files, add the language to `diller`, and choose between them in `sozler`, `t`, `turOf`, `bag`
   and `acilis` (they currently check `dil === "en"`).
3. In `Tema.qml`: `yukle` only accepts `"tr"` and `"en"` for `dil`; add yours. The welcome screen picks it up from `Dil.diller`.
4. Reminder parsing (`hatirlatma.js`) understands Turkish and English words. A new language needs its own day, month and
   keyword lists there; skip it at first and add it when the rest works.
5. The backend scripts in `bin/` use `BOTANIAGENT_DIL` (`tr` or `en`) for their messages; add yours to the `T(tr, en)` helpers.

## Pull requests
- One topic per pull request; describe what you changed and how you tested it.
- Don't loosen the approval rules of the chat (`bin/botaniagent-onay`) in a pull request that does something else.
- Don't add personal data, tokens or screenshots with private content.

## AI-assisted contributions
They are welcome. Say so in the pull request (the template asks), and make sure you have read and tested what the tool wrote.
The project itself was written largely with AI assistance (Claude Code) and directed and reviewed by its author.
