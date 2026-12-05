# Security policy

Botaniagent starts Claude Code (`claude -p`) from a desktop widget, and Claude Code can run commands and tools on your
computer. Every tool call passes through an approval gate (`botaniagent-onay`). Security reports are therefore
taken seriously, especially anything that gets around that gate.

## Reporting a vulnerability
Please **do not open a public issue** for a security problem. Use GitHub's private reporting instead:
the repository's **Security** tab → **Report a vulnerability**.

Include what you did, what you expected, what happened, and your Botaniagent version
(Settings → *Tools and diagnostics* → *Copy diagnostics*; the report contains no personal data).

This is a hobby project maintained by one person, so replies are best-effort, but reports about the following
come first:
- ways to make the approval gate allow something it should block (banking or payment sites, password stores, SSH keys),
- command or argument injection in the helper scripts under `bin/`,
- anything that sends your data somewhere you did not expect (the widget only contacts GitHub, for the update check).

## Supported versions
Only the latest release receives fixes.

*Türkçe:* Güvenlik açıklarını herkese açık issue olarak değil, deponun **Security** sekmesinden
**Report a vulnerability** ile özel olarak bildir.
