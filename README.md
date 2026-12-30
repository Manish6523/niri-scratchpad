# niri-scratchpad: a hidden scratch workspace for niri

> **Status: experimental (v0.1.1, pre-release).** This is an independent patch for
> [niri](https://github.com/niri-wm/niri) v26.04. It is **not** part of official niri and has not
> been merged upstream.

## Demonstration

**[▶ Watch the demo video](https://github.com/Manish6523/niri-scratchpad/releases/download/v0.1.0/niri-scratchpad-demo-compressed.mp4)**


https://github.com/user-attachments/assets/61d8f91f-f6f7-45f5-89bb-62a94323a7a7


A screen recording of niri v26.04 with this patch, using the hidden workspace with terminals. The
video is attached to the [v0.1.0 release](https://github.com/Manish6523/niri-scratchpad/releases/tag/v0.1.0).

## Overview

niri 26.04 with one extra, hidden workspace per monitor that opens **on top of** the workspace
you're on, like Hyprland's special workspace. Put a music player, a terminal or a volume mixer
there and bring it up from anywhere with one key.

It is implemented inside the compositor (not with an external script and ordinary workspaces),
so the hidden workspace never shows up in workspace lists, bars or workspace numbering. It is
the feature requested upstream in
[niri-wm/niri#845 "Scratch workspaces"](https://github.com/niri-wm/niri/issues/845).

## Features

| Shortcut | Action | What happens |
|---|---|---|
| **Super+Alt+X** | `move-window-to-scratchpad` | Sends the focused app to the hidden workspace. Pressed inside it: sends the app back to the workspace underneath. |
| **Super+X** | `toggle-scratchpad` | Shows the hidden workspace on top of the current one (which is dimmed behind it); press again to hide it. |

While it's open, the hidden workspace **is a normal niri workspace**:

- tiling with columns, scrolling, focus left/right, moving columns, resizing
- Super+A (float/tile), fullscreen, closing apps, dragging windows with the mouse
- apps you open while it's shown open inside it
- Super+Shift+1/2/3 moves the app to that workspace (and closes the hidden one)

Apps stay in it until you move them out. Whatever you do inside, Super+X opens and closes it.
It slides in from the top using your `workspace-switch` animation settings.

It stays hidden the rest of the time:

- bars (iNiR, or anything using niri IPC or the `ext-workspace` protocol) show only your own
  workspaces; while the hidden workspace is open, they keep highlighting the one underneath
- Super+1/2/3, Super+Up/Down, gestures and the overview never land on it; using them closes it first
- `niri msg workspaces` doesn't list it. Its apps are still listed by `niri msg windows` and in
  taskbars, with no workspace, so they never look closed to bars and scripts
- the Alt+Tab window switcher leaves its apps out while it's closed

## Architecture

All changes are in `scratchpad.patch` (11 files of niri):

- **Layout** (`src/layout/monitor.rs`, `mod.rs`, `workspace.rs`): every monitor gets one extra
  `Workspace` flagged `is_special`, always kept last, after niri's usual empty workspace. Opening
  it makes it the active workspace and remembers the workspace underneath
  (`special_return`); closing it goes back. Workspace navigation, cleanup and numbering skip it.
  It is drawn over the workspace underneath with a black layer at 45% opacity in between, and
  its open/close animation reuses niri's `workspace-switch` animation config.
- **Actions** (`niri-config`, `niri-ipc`, `src/input/mod.rs`): two new actions,
  `toggle-scratchpad` and `move-window-to-scratchpad` (with optional `--id`), usable from key
  binds and `niri msg action`.
- **Hiding** (`src/ipc/server.rs`, `src/protocols/ext_workspace.rs`, `src/ui/mru.rs`): the
  special workspace is filtered out of IPC workspace lists and events, the `ext-workspace`
  protocol and the window switcher. "Active workspace" reported to clients is the one underneath.
  Its windows stay in IPC window lists and taskbars, reported with no workspace. The screen
  reader (`src/a11y.rs`) announces it as "Scratchpad".
- **Monitors**: each monitor has its own hidden workspace. When one of several monitors is
  unplugged, its hidden workspace's apps move to another monitor as a regular workspace. When the
  only monitor goes away and comes back, its hidden workspace stays hidden.

`scratchpad-v1-floating.patch` is an earlier, discarded design kept for reference: hidden windows
were taken out of all workspaces and shown floating on the current workspace. Making such a window
tiled released it from the scratchpad for good, so it never behaved like a real workspace. It is
not installed. See [CHANGELOG.md](CHANGELOG.md).

## Install (Arch Linux)

Requires Arch Linux (or an Arch-based distro with `pacman`/`makepkg`) and niri already set up.

```bash
git clone https://github.com/Manish6523/niri-scratchpad.git
cd niri-scratchpad
bash install.sh
```

1. Builds the pacman package `niri-scratchpad` from Arch's own niri 26.04 recipe plus
   `scratchpad.patch` (10–20 minutes; `makepkg` asks for sudo to install build tools).
2. Installs it in place of `niri` (if Arch's `niri` is installed, pacman asks you to confirm
   removing it: answer `y`).
3. Adds the two binds, checked with `niri validate` (restoring the file unchanged if they fail),
   to whichever config file you use:
   - `~/.config/niri/config.d/90-user-extra.kdl` if it exists (iNiR's own file for user binds,
     which it never overwrites), otherwise
   - your main `~/.config/niri/config.kdl`.
4. **Log out and back in** to start the new niri.

Options: `--jobs N` (default 4; lower it if the build runs out of memory), `--run-tests`.

### Uninstall

Go back to Arch's niri: `bash install.sh --uninstall`, then log out and back in. This removes the
two binds and reinstalls Arch's official `niri` package.

## Configuration and keybindings

The installer adds these binds, between `// NIRI-SCRATCHPAD BEGIN` and `// NIRI-SCRATCHPAD END`:

```kdl
binds {
    Mod+Alt+X hotkey-overlay-title="Send app to / from the hidden workspace" { move-window-to-scratchpad; }
    Mod+X     hotkey-overlay-title="Show / hide the hidden workspace"        { toggle-scratchpad; }
}
```

To use other keys, edit that block. The installer refuses to run if Super+X or Super+Alt+X is
already bound elsewhere. There are no other settings: the dim opacity is fixed, and the animation
follows `animations { workspace-switch { ... } }`.

## IPC commands

```bash
niri msg action toggle-scratchpad
niri msg action move-window-to-scratchpad            # focused window
niri msg action move-window-to-scratchpad --id 42    # window by id (from `niri msg windows`)
```

## Known limitations

- **Experimental.** It is installed and used on the author's own Arch Linux system; it has not
  been tested more widely.
- **niri v26.04 only.** The patch does not apply to niri's current main branch (it conflicts in
  `src/layout/`). `pacman -Syu` won't replace this build, and a newer niri needs the patch updated
  first.
- **Arch Linux only.** The installer needs `pacman` and `makepkg`.
- **One hidden workspace per monitor.** There are no named or multiple scratch workspaces.
- **Several monitors:** if a monitor is unplugged while another is connected, its hidden apps move
  to the other monitor as a normal workspace, and reconnecting doesn't hide them again.
- **No IPC state:** nothing in `niri msg` reports whether the hidden workspace is open.
- Toggling does nothing while a window is being dragged with the mouse.

## Testing

`scratchpad.patch` adds tests to niri's layout test suite (`src/layout/tests.rs`):

- fifteen tests for the hidden workspace: it adds no listed workspace; it works like a normal
  workspace while open; it closes on workspace navigation; windows move to numbered workspaces;
  sending a window back from inside; the overview and output loss; open/close animation;
  focus-follows-mouse keeping it open; and, added in v0.1.1, one for each fixed bug: dragging
  inside it, dropping a window from another monitor onto it, opening it during a drag, its
  windows staying listed, auto-back-and-forth, sending during a switch animation, and plugging
  in a monitor
- `ToggleScratchpad`, `MoveWindowToScratchpad` and `FocusWindowWithoutRaising` added to niri's
  randomized (proptest) layout operations
- two existing niri tests updated for the extra workspace each monitor now has

Result on 2026-12-30 (v0.1.1), niri v26.04 + `scratchpad.patch`, Arch Linux, rustc 1.100.1,
`cargo test --all --exclude niri-visual-tests --locked`: **232 passed, 0 failed, 0 ignored**
(niri 210, including all fifteen scratchpad tests; niri-config 19; niri-ipc 2; doc tests 1).
Each of the seven new tests was also run without its fix and failed. The visual tests were not
run, and passing tests do not replace testing by hand.

To run niri's whole test suite, including these, while building: `bash install.sh --run-tests`.

## Upstream status

Not merged into niri. The upstream feature request is
[niri-wm/niri#845](https://github.com/niri-wm/niri/issues/845). A different approach
(configurable hidden workspaces) is in an open draft pull request,
[niri-wm/niri#2997](https://github.com/niri-wm/niri/pull/2997). This patch has not been submitted
upstream; see [AI assistance](#ai-assistance) for why it cannot be submitted as it is.

## AI assistance

The project was conceived and directed by Manish Sharma, who defined the requirements and guided
the development. The scratchpad implementation (`scratchpad.patch`, including its tests), the
earlier floating-window design and the installer were generated with an AI coding agent. The
release documentation (this README, `AUTHORS.md`, `CHANGELOG.md`, `CONTRIBUTING.md`, the GitHub
templates and the license notices) was written with Claude (Anthropic) as a coding agent.

niri's [contribution policy](https://github.com/niri-wm/niri/blob/main/CONTRIBUTING.md) does not
accept LLM-written code, tests or pull request text, so this patch cannot be submitted to niri as
it is.

## Authors and acknowledgements

The compositor-level scratchpad implementation in this repository was developed by Manish Sharma
([@Manish6523](https://github.com/Manish6523)) in December 2026, with an AI coding agent (see
[AI assistance](#ai-assistance)).

The project is based on upstream [niri](https://github.com/niri-wm/niri), created by Ivan
Molodetskikh ([@YaLTeR](https://github.com/YaLTeR)), and builds upon the work of its contributors.
`PKGBUILD` is based on Arch Linux's official niri package. See [AUTHORS.md](AUTHORS.md).

## Files

- `install.sh`: the installer
- `PKGBUILD`: Arch's official niri recipe, renamed to `niri-scratchpad`, plus the patch
- `scratchpad.patch`: the change to niri (layout, IPC, actions, tests)
- `scratchpad-v1-floating.patch`: the earlier floating-windows version, kept for reference

`install.sh` downloads niri's own source itself (via `PKGBUILD`); no niri checkout is needed or
included in this repo.

## License

[GPL-3.0-or-later](LICENSE), the same license as niri. niri's code is copyright Ivan Molodetskikh
and the niri contributors; the changes in this repository are copyright 2026 Manish Sharma.
