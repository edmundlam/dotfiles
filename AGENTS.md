# AGENTS.md

This file guides coding agents working in this repository.

This repo holds Edmund's personal macOS dotfiles. It is public, so it must not contain Poka-specific or machine-specific content.

## Install

`./install` syncs the Dotbot submodule (`git/submodules/dotbot`) and runs Dotbot with `install.conf.yaml`. The manifest has three phases:

1. **clean** removes broken symlinks in `~`.
2. **link** symlinks files in `~` and `~/.config` to this repo. To add a config, add a `link` entry.
3. **shell** makes zsh the default shell and clones the zsh plugins into `zsh/plugins/` (gitignored). On `mac-2019` it installs the MacPorts packages listed in `macos/ports.txt` (one port per line) and no Homebrew packages. To add a CLI tool, add its port to that file. `bat` and `git-delta` are commented out in `macos/Brewfile` for that reason, and the `update` and `outdated` aliases in `zsh/aliases.zsh` use `port` for formulae and `brew` for casks. On `master` this phase also installs Homebrew and runs `brew bundle --file=macos/Brewfile`.

`./install --except shell` runs only `clean` and `link`. Dotbot has no dry run for shell steps, so a full `./install` runs `sudo`, edits `/etc/shells` and runs `chsh`.

There is no build or test suite. Check edits as follows:

- zsh: `zsh -n <file>`, then `reload` (an alias for `source ~/.zshrc`).
- Brewfile: `brew bundle check --file=macos/Brewfile`.

## How the pieces connect

- `zsh/zshrc` sets `DOTFILES=$HOME/workspace/github/dotfiles` and uses `zsh/` as oh-my-zsh's `ZSH_CUSTOM`, so every `zsh/*.zsh` file loads automatically.
- `zsh/extra.zsh` is gitignored and holds machine-only settings and secrets. Put per-machine changes there, not in `zshrc`.
- Karabiner is configured through Goku. `karabiner/karabiner.edn` is linked to `~/.config/karabiner.edn`, and `hammerspoon/init.lua` watches it and runs `/opt/homebrew/bin/goku` to regenerate `karabiner.json`. Never edit `karabiner.json` directly.
- Hammerspoon reloads itself on save through the `ReloadConfiguration` Spoon. Its `herdrMouseNav` eventtap maps mouse back/forward to F18/F19 while Herdr is frontmost.
- `herdr-app/` is linked from `~/.config/herdr-app`. Its `.gitignore` is a whitelist that tracks only Edmund's files (`my-*` layouts and mods, `keys.json`, `settings.json`, `programs.json`, `AGENTS.local.md`, `changelog.md`). Herdr rewrites everything else, including `herdr-app/AGENTS.md`. Before changing Herdr config, read `herdr-app/AGENTS.md` and `herdr-app/AGENTS.local.md`.

## Herdr checks

After any Herdr change, run these checks:

```bash
herdr-app status | jq '{layout, errors}'   # expect "my-layout" and []
herdr-app check ~/.config/herdr-app/mods/my-agents   # likewise my-menu, my-spaces
```

The checks print reload warnings, but they still pass. Add a line to `herdr-app/changelog.md` for every user-visible change.

## Gotchas

- `cp`, `mv` and `rm` are aliased to `-i` in `zsh/aliases.zsh`, except in shells where `CLAUDECODE` is set. Without a tty the prompt reads EOF, skips the operation and still exits 0. Agents that do not set `CLAUDECODE` must call `command cp`, `command mv` and `command rm`.
- Tools rewrite tracked files. Sourcetree rewrites `git/gitconfig`, and installers such as LM Studio append absolute home paths to `zshrc`. Review those diffs before committing, and use `~` or `$HOME` instead of `/Users/...`.
- Quit Herdr before checking out a commit without `herdr-app/`, such as one older than the Herdr merge or on `mac-2019`. Git deletes the config, Herdr writes default `keys.json` and `settings.json`, and those untracked files then block `git pull`.
- The `mac-2019` branch is for the 2019 Intel MacBook Pro and stays separate from `master` on purpose (decided in issue #4). Herdr's cask and the hardcoded `/opt/homebrew` paths are Apple Silicon only.
- **Updating Herdr on `mac-2019`:** Herdr has no Intel build and is compiled from source. Read `docs/herdr-update.md` first.
- **Before making a change the user might want on both Macs**, read `docs/branch-workflow.md`. It says which branch the change goes on and how it reaches the other one. This applies most to `Brewfile`, `zshrc`, `gitconfig`, `gitignore_global`, `aliases.zsh` and `hammerspoon/`. If it is unclear whether a change is shared, ask.

## Workflow

Shared changes go to `master`, either through a draft PR (squash-merged) or as a direct push for small changes. On `mac-2019`, Intel-only changes are committed directly to the branch. See `docs/branch-workflow.md`.
