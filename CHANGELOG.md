# Changelog

All notable changes to this project are listed here. Versions follow
[Semantic Versioning](https://semver.org/); 0.x releases are experimental.

## [0.1.1] - 2026-12-30 (pre-release)

Bug-fix release. Still experimental, still niri v26.04 only. Rebuild and reinstall with
`bash install.sh`, then log out and back in.

### Fixed

- **Crash:** niri crashed (ending the session) when a window dragged with the mouse was dropped
  onto an open hidden workspace, for example when dragging a window from one monitor to another
  monitor where it was open.
- Dragging windows with the mouse inside the open hidden workspace did nothing; it now works,
  with the drop-position hint shown inside it.
- Closing the hidden workspace made niri report its windows as closed over IPC
  (`niri msg event-stream` sent `WindowClosed`, then `WindowOpenedOrChanged` when reopened).
  Its windows are now always listed, with no workspace, so `niri msg windows` shows their ids
  (for `move-window-to-scratchpad --id` and `focus-window --id`) and taskbars stay up to date.
- Windows closed inside the open hidden workspace now play niri's close animation.
- The screen reader announced a wrong workspace number when the hidden workspace opened; it
  now announces "Scratchpad".
- With `workspace-auto-back-and-forth`, pressing the number of the workspace under the open
  hidden workspace jumped to the previous workspace; it now just closes the hidden workspace.
- `move-window-to-scratchpad` did nothing while a workspace-switch animation was running.
- Plugging in a monitor closed the open hidden workspace even when no workspace had to move.
- `niri msg action toggle-scratchpad --help` described the old floating design.
- With no monitor connected, hidden windows were listed with the id of a workspace that is not
  listed.
- `install.sh --help` printed a stray line; `--uninstall` now finds the binds in either config
  file; the check for existing Super+X / Super+Alt+X binds also catches other spellings
  (`Mod+x`, `Alt+Super+X`); an unused step for a debug package that is never built was removed.

### Changed

- `PKGBUILD`: `pkgrel` 5, so pacman sees the rebuilt package as an update.
- Seven new layout tests, one for each fixed layout bug; each fails without its fix.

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

[0.1.1]: https://github.com/Manish6523/niri-scratchpad/releases/tag/v0.1.1
[0.1.0]: https://github.com/Manish6523/niri-scratchpad/releases/tag/v0.1.0
