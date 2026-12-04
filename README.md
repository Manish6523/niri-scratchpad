# niri-hidden: a hidden workspace for niri, like Hyprland's special workspace

niri 26.04 with one extra, hidden workspace per monitor that opens **on top of** the workspace
you're on.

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

It stays hidden the rest of the time:

- the bar (iNiR) shows only your own workspaces; while the hidden workspace is open, the bar keeps
  highlighting the one underneath
- Super+1/2/3, Super+Up/Down, gestures and the overview never land on it; using them closes it first
- `niri msg workspaces` doesn't list it; its apps are listed with no workspace

Also from a terminal: `niri msg action toggle-scratchpad` and
`niri msg action move-window-to-scratchpad [--id N]`.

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

Go back to Arch's niri: `bash install.sh --uninstall`, then log out and back in.

## Good to know

- **Updates:** `pacman -Syu` won't replace this build. A newer niri needs the patch updated first.
- **Several monitors:** each monitor has its own hidden workspace. If a monitor is unplugged, its
  hidden apps move to another monitor as a normal workspace; reconnecting doesn't hide them again.

## Files

- `install.sh`: the installer
- `PKGBUILD`: Arch's official niri recipe, renamed to `niri-scratchpad`, plus the patch
- `scratchpad.patch`: the change to niri (layout, IPC, actions, tests)
- `scratchpad-v1-floating.patch`: the earlier floating-windows version, kept for reference

`install.sh` downloads niri's own source itself (via `PKGBUILD`) — no niri checkout is needed
or included in this repo.
