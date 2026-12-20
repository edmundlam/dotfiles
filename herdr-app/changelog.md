# Herdr changelog

What changed in my Herdr setup, newest first. `AGENTS.local.md` describes how it works; the code is in this folder.

Everything runs from clones of Herdr's shipped layout and mods (`my-layout`, `my-agents`, `my-menu`, `my-spaces`, `my-files`),
so Herdr updates don't reach them. To go back to stock Herdr: `herdr-app do layout.switch '{"name":"main"}'`.

## 2026-12-19

### Changed

- **New Claude session here opens an unnamed tab.** The tab shows its number until Claude titles the session, then
  follows the session's title. New terminal here still names its tab `(new) <folder>`.
- **Copy agent ID copies the session's address now.** The hover button, the right-click item (now "Copy agent address")
  and F8 copy `uds:/tmp/cc-socks/<pid>.sock`, which `SendMessage` accepts. Claude Code 2.1.345 made session names
  auto titles that change mid-session, and an old name stops working (anthropics/claude-code#117533).

## 2026-12-18

### New

- **Right-click a file or folder in the Files tab** for Insert `@path` (pastes `@<relative path> ` into the focused
  terminal through the clipboard, without Enter), Copy relative path and Copy absolute path.
- **Mouse back/forward in the Files tab.** With the pointer over the Files panel, the mouse buttons go back and forward
  between the tree and the files you opened; elsewhere they still move between terminals.

## 2026-12-15

### Changed

- **Herdr is built from the v0.1.21 release on this Mac.** Herdr publishes no Intel build, so the clone at `~/workspace/github/herdr-app` is checked out at the release tag and installed with `ZIG=/opt/local/bin/zig-0.16 bash scripts/install-macos`. The build needs Zig 0.16 exactly; the unversioned `zig` port is 0.17 and fails.
- **Self-updates are off** (`"updates": "off"` in `settings.json`), so a future Intel build cannot replace the compiled one.

## 2026-12-01

### New

- **F8 copies the agent ID.** Pressing F8 in a Claude Code pane copies its agent ID; in any other pane it
  says it isn't a Claude session.
- **Config in dotfiles.** `./install` installs Herdr and links `~/.config/herdr-app`, so the setup moves to any Mac.
- **Rename tab / Rename space.** The right-click menus say what they rename, and the prompt opens with the current
  name filled in.
- **Right-click menu on agents.** Right-clicking an agent in the agents sidebar offers Rename tab, Copy agent ID,
  Pin/Unpin, New terminal here, New Claude session here and Close.
- **Mouse back/forward.** The mouse back and forward buttons move through the agents and terminals you focused, like a
  browser. Needs Hammerspoon with Accessibility access.
- **Copy agent ID.** Hovering a Claude Code agent shows a copy button that copies its agent ID (the name `ListAgents`
  and `SendMessage` use).

### Known limits

- Mouse back/forward works only while the agents sidebar is shown, and its history resets when Herdr restarts.
- The agent menu has no keyboard navigation; Esc or a click outside closes it.
- The tab bar's right-click still uses Herdr's own menu, so its Rename opens a blank prompt.
- Saving an unchanged name on an unnamed tab or space fixes the name: it stops following the repo or Claude's title.
- Copy agent ID works only for Claude sessions on this Mac, and F8 only while the agents sidebar is shown.
