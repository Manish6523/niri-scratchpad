# Changelog

All notable changes to this project are listed here. Versions follow
[Semantic Versioning](https://semver.org/); 0.x releases are experimental.

## [0.1.0] - 2026-12-18 (pre-release)

First release. Experimental: built for and tested only against niri v26.04.

### Added

- A hidden scratch workspace on every monitor, opened on top of the current workspace
  (`toggle-scratchpad`) with a slide animation and a dimmed background.
- `move-window-to-scratchpad [--id N]`: sends a window to the hidden workspace, or back to the
  workspace underneath when used inside it.
- While open, the hidden workspace is a normal niri workspace: scrollable tiling, floating
  windows, fullscreen, resizing and mouse dragging.
- The hidden workspace is left out of `niri msg workspaces`, the IPC event stream, the
  `ext-workspace` protocol (bars), the overview and the window switcher (while closed).
- Layout tests for the new behaviour, and the two new actions added to niri's randomized
  layout tests.
- `install.sh` and `PKGBUILD` to build and install it on Arch Linux, with `--uninstall` to go
  back to Arch's niri.

### Design history

- `scratchpad-v1-floating.patch` (not installed, kept for reference): the first design, where
  hidden windows were taken out of all workspaces and shown as floating windows on the current
  workspace. It was replaced because making such a window tiled (Super+A) permanently released
  it from the scratchpad, so it never behaved like a real workspace. The current design
  (`scratchpad.patch`) is a real hidden workspace instead.

[0.1.0]: https://github.com/Manish6523/niri-scratchpad/releases/tag/v0.1.0
