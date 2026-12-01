# Herdr changelog

What we changed in Herdr (and the tools around it), newest first. The current setup is described in
`~/.config/herdr-app/AGENTS.local.md`; Herdr's own guide is `~/.config/herdr-app/AGENTS.md`.

Herdr's shipped layouts and mods are read-only (replaced on every start), so every change lives in a clone:
layout `my-layout` (clone of `main`) and mod `my-agents` (clone of `agents`). To drop all of it:
`herdr-app do layout.switch '{"name":"main"}'`.

## 2026-12-01

### Config moved into dotfiles

- `~/.config/herdr-app` moved to `~/workspace/github/dotfiles/herdr-app` and symlinked back; `install.conf.yaml` links it, so `./install` sets Herdr up on any Mac. Its own `.git` was dropped: dotfiles git tracks it now, through the same whitelist `.gitignore`.
- This changelog moved here too (it was in a work notes repo).

### `~/.config/herdr-app` under git

- `git init` in `~/.config/herdr-app` (local only, no remote). A whitelist `.gitignore` tracks only our files: `my-*` layouts and mods (without the app-written `gpui-kit.d.ts` / `jsconfig.json`), `keys.json`, `settings.json`, `programs.json`, `AGENTS.local.md`. Everything else is rewritten by Herdr.
- The Hammerspoon part already lives in the dotfiles repo: `~/.hammerspoon` is a symlink to `~/workspace/github/dotfiles/hammerspoon`.

### "Rename tab" / "Rename space", with the current name filled in

The right-click menus say what they rename, and the rename prompt opens with the current name filled in and selected (type to replace it, or edit it).

- `mods/my-agents/main.js`: the agent menu's item is **Rename tab**; it opens Herdr's `prompt` dialog (`openOverlay({mod: "prompt", kind: "dialog", props: {title, value, command}})`) with the name the list shows: the tab's name, or the agent's own title when the tab is unnamed.
- Cloned `menu` → `my-menu`: the space menu's item is **Rename space**, same prompt, filled with the space's shown name (`openRenamePrompt`).
- Cloned `spaces` → `my-spaces`: its right-click opens `my-menu` instead of `menu`. `my-layout`'s spaces block now uses `my-spaces`.
- Herdr's own `tab.rename` / `space.rename` without a name open a blank prompt, hence opening `prompt` ourselves; it already supports a `value` prop.
- Limits: saving an unchanged name of an unnamed space or tab makes the name fixed (it stops following the repo or Claude's title). The tab bar's right-click still uses Herdr's `menu` (blank "Rename"): its `tabs` mod isn't cloned.
- Fixed: Rename tab selected its text ~0.6 s late. The agent menu ran the action before closing, so the prompt opened while the menu popup still had focus; the prompt's own 600 ms focus retry was what finally focused it. The menu now closes before sync actions (as Herdr's `menu` does) and only waits for async ones (Copy agent ID).
- Dead end: tried measuring Herdr's own rename prompt by running `herdr-app do tab.rename` from the CLI; it opens nothing from there (no person to ask). Don't run UI commands against Edmund's window to probe.

### Right-click menu on agents in the agents sidebar

Right-clicking an agent row (full or collapsed sidebar) opens a menu, like the spaces sidebar's.

- Items: **Rename** (the agent's tab, via `tab.rename`, which asks for the name; the list shows tab names), **Copy agent ID** (Claude Code agents on this machine only), **Pin to the top / Unpin**, **New terminal here** and **New Claude session here** (`tab.new` in the agent's space, starting in the agent's live folder, named `(new) <last folder name>`, e.g. `(new) dotfiles`; the second runs `claude`), **Close** (`pane.close`: ends this agent's terminal, and its tab if it was the only pane; no confirmation, like Herdr's own tab menu).
- `mods/my-agents/main.js`: `openAgentMenu(a)` opens a popup copy of `my-agents` with `props.agentMenu`, rendered by `agentMenu(t)`, the same way the mod's sort menu works. Right-click is `on_mouse_down("right")` with `stop_propagation`, so it doesn't also focus the agent.
- Why not Herdr's shared `menu` mod: its items are fixed per menu type (space, tab, pane), so agent items would need a clone of `menu`, and Copy agent ID lives in `my-agents`.
- Limits: no ↑/↓/Enter keyboard navigation (Esc and clicking outside close it). The popup closes only after an action settles, because closing a mod copy cancels its pending calls (Copy agent ID is async).

### Mouse back/forward through focus history

Like PyCharm's back/forward: the mouse back button returns to the agent or terminal you were on before; forward goes the other way.

- `mods/my-agents/history.js`: `FocusHistory`, a back/forward stack of focused terminals (50 entries, browser-style: a new visit after going back drops the forward entries, closed terminals are skipped).
- `mods/my-agents/main.js`: records `focused().terminal` on every render; handles the `back` / `forward` mod commands with `pane.focus`.
- `keys.json`: `f18` → `my-agents.back`, `f19` → `my-agents.forward`. Editing it makes the file ours, so Herdr stops adding new default shortcuts on upgrade. Backup: `keys.json.bak-2026-12-01`.
- `~/.hammerspoon/init.lua`: `herdrMouseNav` eventtap turns mouse buttons 4/5 into F18/F19 while Herdr (`dev.herdr.app`) is frontmost. Backup: `~/.hammerspoon/init.lua.bak-2026-12-01`.
- Limits: only works while the agents sidebar is shown (mod commands reach shown copies only); history resets when Herdr restarts; plain (non-agent) terminals may not be recorded if focusing them doesn't redraw the sidebar.

Decisions and dead ends:
- Herdr's `keys.json` can't bind mouse buttons, and a mod only sees mouse clicks over itself, hence the key indirection.
- First tried `ctrl-opt-cmd-←/→`: those are Rectangle's "move window to previous/next display".
- First tried Karabiner: it isn't running (only its driver), and `~/.config/karabiner/karabiner.json` is generated by Goku from `~/workspace/github/dotfiles/karabiner/karabiner.edn`, so direct edits get overwritten. Reverted to the original.
- Fixed: forward did nothing because the sidebar redraw right after `back` still saw the old terminal and recorded it as a new visit, clearing the forward entries. `FocusHistory` now ignores visits until focus lands on the target (1 s timeout).

### Copy a Claude session's agent ID from the agents sidebar

Hovering a Claude Code row in the agents sidebar shows a copy icon next to the pin; clicking it copies the session's agent ID (the name `ListAgents` / `SendMessage` use, e.g. `dotfiles-0e`) and shows a toast. Clicking the rest of the row still switches to the agent.

- Cloned layout `main` → `my-layout` (now active) and mod `agents` → `my-agents`; pointed `my-layout`'s agents block at `my-agents`.
- `mods/my-agents/main.js`: `claudeAgentId` / `copyClaudeAgentId`, and a hover-only copy button (`mods/my-agents/copy.svg`) that calls `stop_propagation`. Lookup: `hc get <terminal> --json` → `.foreground.pid` → `~/.claude/sessions/<pid>.json` → `.name` → `pbcopy`. Local terminals only.
- Added `~/.config/herdr-app/AGENTS.local.md` describing the setup.

### Related, outside Herdr: agent ID in the Claude Code status line

- `~/.claude/scripts/statusline-agent-name.sh` + a `custom-command` widget at the start of line 1 in `~/.config/ccstatusline/settings.json` (backup: `settings.json.bak`). Shows the session's agent ID in every Claude Code status line.
