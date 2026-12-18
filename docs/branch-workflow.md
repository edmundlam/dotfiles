# Branch workflow: `master` and `mac-2019`

This page explains how a change moves between `master` (Apple Silicon, Homebrew) and `mac-2019` (Intel, MacPorts). The branches stay separate on purpose, as decided in https://github.com/edmundlam/dotfiles/issues/4.

## Why two branches

`mac-2019` differs from `master` in how software is installed and updated. The differences are concentrated in `install.conf.yaml`, `macos/Brewfile`, `macos/ports.txt`, `hammerspoon/init.lua`, `zsh/zshrc`, `zsh/aliases.zsh` and `zsh/exports.zsh`. Putting both in one branch would need an architecture check in each of those files.

`master` is an ancestor of `mac-2019`. The Intel branch is always `master` plus the Intel differences.

## Deciding where a change goes

| The change | Where it goes |
|---|---|
| Both Macs should have it | `master` first, then merge `master` into `mac-2019` |
| Only the Intel Mac needs it (MacPorts packages, `~/.local/bin` paths, Intel `update` alias) | Commit on `mac-2019` only |
| Only the Apple Silicon Mac needs it | `master` only. It reaches `mac-2019` on the next merge, so guard or revert it there if it breaks Intel |

If it is unclear which row applies, ask the user before editing.

## A shared change

1. Update local `master`: `git checkout master && git pull`.
2. Make the change in one of two ways:
   - **PR:** branch off `master`, commit, and open a draft PR. PRs are squash-merged. Use this when the change needs review or spans several commits.
   - **Direct:** commit on `master` and push. Use this for small, self-contained changes such as a `.gitignore` entry or a doc fix.
3. After the PR merges or the push lands, update `master` again and run `git checkout mac-2019 && git merge master`.
4. Resolve conflicts in files both branches edit, usually `macos/Brewfile`, `zsh/aliases.zsh` and `zsh/zshrc`. Keep the Intel side of each Intel-only hunk.
5. Push `mac-2019`.

## A shared change that was made on `mac-2019` first

Never merge `mac-2019` into `master`, because that would bring the whole Intel setup with it.

1. Update `master`. For a PR, branch off it; for a direct push, work on it.
2. Cherry-pick the commit with `git cherry-pick <commit>`, or take a whole shared file with `git checkout mac-2019 -- <path>`. If the commit mixes shared and Intel-only lines, apply only the shared hunks by hand.
3. Open a PR to `master` or push `master` directly, then merge `master` back into `mac-2019` as above. Git sees the change is already there, so it does not conflict.

Commit shared and Intel-only changes separately. A mixed commit cannot be cherry-picked as it is.

## When to revisit

Reopen the one-branch question if the Intel Mac goes away, which would let `mac-2019` be archived, or if Homebrew regains Intel support.
