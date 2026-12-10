# dotfiles

This repository contains my personal dotfiles for macOS. Dotfiles are configuration files that are used to 
customize and personalize your system. This repo is intended to help me quickly set up a new system to my 
liking and to keep track of the changes I make to my configurations.


## Run the configuration manifest

```bash
./install
```

## Branches

`master` targets Apple Silicon Macs and installs software with Homebrew. `mac-2019` targets the 2019 Intel MacBook Pro and installs software with MacPorts. A change that both Macs need goes on `master` first and is then merged into `mac-2019`. See [docs/branch-workflow.md](docs/branch-workflow.md) for the full process.

## References:

Heavily inspired from @marcaube's [dotfiles](https://github.com/marcaube/dotfiles)https://github.com/marcaube/dotfiles
