# Updating Herdr on the Intel Mac

Herdr publishes no `macos-x86_64` build, so this Mac compiles it from source. The clone is `~/workspace/github/herdr-app`, and `~/Applications/Herdr.app` is built from it. Self-updates are off (`"updates": "off"` in `herdr-app/settings.json`), because the updater has no Intel target and a future Intel build would replace the compiled one.

## Steps

1. Read what changed: `git fetch --tags`, then diff `CHANGELOG.md` and `api/` between the installed version and the new tag.
2. Check out the release tag with `git checkout <tag>`. The clone should be clean and on a tag, not on `master`.
3. Confirm the required Zig version in `vendor/ghostty/build.zig.zon` (`minimum_zig_version`). The build rejects any other version.
4. Build and install with `ZIG=/opt/local/bin/zig-0.16 bash scripts/install-macos`. `just` is not installed, and `just install` runs this same script. The build takes about 3 minutes with a warm cache and about 10 minutes from cold.
5. Quit and reopen Herdr, then run the checks in `AGENTS.md` under "Herdr checks".
6. Add an entry to `herdr-app/changelog.md`.

## Zig

The build needs the exact Zig version the vendored ghostty pins, currently 0.16.0. The MacPorts `zig` port tracks the newest release (0.17 at the time of writing) and fails with `does not meet the required build version`. Install the versioned port instead (`sudo port install zig-0.16`) and keep it in `macos/ports.txt`. When a release pins a newer Zig, install that `zig-0.NN` port and change the `ZIG` path.
