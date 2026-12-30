#!/usr/bin/env bash
# Install niri with a hidden scratchpad on Arch Linux, plus its key binds.
#
#   bash install.sh               build and install niri-scratchpad, add Super+Alt+X / Super+X
#   bash install.sh --uninstall   remove the binds and go back to Arch's official niri
#
# Options:
#   --run-tests   also run niri's test suite during the build (slower)
#   --jobs N      parallel build jobs (default 4; lower it if the build runs out of memory)
#
# What it changes:
#   - Builds the pacman package "niri-scratchpad" (niri 26.04 + scratchpad.patch) and installs
#     it in place of "niri" (pacman asks you to confirm the swap).
#   - Adds two binds between "// NIRI-SCRATCHPAD BEGIN" and "// NIRI-SCRATCHPAD END", to
#     ~/.config/niri/config.d/90-user-extra.kdl if you use iNiR (the file it never overwrites),
#     otherwise to your main ~/.config/niri/config.kdl.
set -euo pipefail

# Copyright (C) 2026 Manish Sharma (@Manish6523)
# SPDX-License-Identifier: GPL-3.0-or-later

here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
niri_dir="${XDG_CONFIG_HOME:-$HOME/.config}/niri"
inir_kdl="$niri_dir/config.d/90-user-extra.kdl"
main_kdl="$niri_dir/config.kdl"
build_dir="${XDG_CACHE_HOME:-$HOME/.cache}/niri-scratchpad-build"
begin="// NIRI-SCRATCHPAD BEGIN"
end="// NIRI-SCRATCHPAD END"

uninstall=false
run_tests=false
jobs=4
while [ $# -gt 0 ]; do
    case "$1" in
        --uninstall) uninstall=true ;;
        --run-tests) run_tests=true ;;
        --jobs) jobs="${2:?--jobs needs a number}"; shift ;;
        -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

say() { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

strip_block() { sed "\|^[[:space:]]*$begin|,\|^[[:space:]]*$end|d" "$1"; }

# Write $2 into $1 with a backup; roll back if the installed niri rejects the config.
apply_config() {
    local file="$1" content="$2" backup="$1.niri-scratchpad-backup"
    cp -p "$file" "$backup"
    printf '%s' "$content" > "$file"
    if ! niri validate >/dev/null 2>&1; then
        cp -p "$backup" "$file"
        niri validate || true
        die "niri rejected the new config; $file was restored unchanged."
    fi
    echo "Updated $file (backup: $backup)"
}

[ "$(id -u)" -ne 0 ] || die "Run this as your normal user, not root (it asks for sudo when needed)."
command -v pacman >/dev/null && command -v makepkg >/dev/null || die "This installer is for Arch Linux (pacman + makepkg)."
if [ -f "$inir_kdl" ]; then
    user_kdl="$inir_kdl"
elif [ -f "$main_kdl" ]; then
    user_kdl="$main_kdl"
else
    die "Cannot find $main_kdl (is niri installed and configured?)"
fi

if $uninstall; then
    # The binds may be in either file (e.g. iNiR's file was created after installing).
    for f in "$inir_kdl" "$main_kdl"; do
        if [ -f "$f" ] && grep -q "$begin" "$f"; then
            say "Removing the scratchpad binds from $f"
            cp -p "$f" "$f.niri-scratchpad-backup"
            printf '%s\n' "$(strip_block "$f")" > "$f"
            echo "Updated $f"
        fi
    done
    if pacman -Q niri-scratchpad >/dev/null 2>&1; then
        say "Reinstalling Arch's official niri (confirm removing niri-scratchpad)"
        sudo pacman -S niri
    fi
    niri validate >/dev/null 2>&1 && echo "niri config is valid."
    say "Done. Log out and back in to run the official niri again."
    exit 0
fi

# Refuse early if Super+X or Super+Alt+X is already bound outside our own block.
conflicts=""
for f in "$niri_dir/config.kdl" "$niri_dir"/config.d/*.kdl; do
    [ -f "$f" ] || continue
    # Any order and case of Mod/Super/Win (+ optional Alt) with X, e.g. Mod+x or Alt+Super+X.
    hits=$(strip_block "$f" \
        | grep -niE '^[[:space:]]*((mod|super|win|alt)\+)+x[[:space:]{]' \
        | grep -iE '(mod|super|win)\+' || true)
    [ -n "$hits" ] && conflicts+="$f:"$'\n'"$hits"$'\n'
done
[ -z "$conflicts" ] || die "Super+X or Super+Alt+X is already bound. Nothing was changed:"$'\n'"$conflicts"

say "Building niri-scratchpad (niri 26.04 + hidden scratchpad). This takes 10-20 minutes."
rm -rf "$build_dir"
mkdir -p "$build_dir"
cp "$here/PKGBUILD" "$here/scratchpad.patch" "$build_dir/"
check_flag=--nocheck
$run_tests && check_flag=
(
    cd "$build_dir"
    # -s installs build dependencies, -i installs the package, -C starts from clean sources.
    CARGO_BUILD_JOBS="$jobs" makepkg -siC $check_flag
)

pacman -Q niri-scratchpad >/dev/null 2>&1 || die "niri-scratchpad was not installed (did you decline the swap?)."
echo "Installed: $(pacman -Q niri-scratchpad) — $(niri --version)"

say "Adding the binds"
block="$begin
binds {
    Mod+Alt+X hotkey-overlay-title=\"Send app to / from the hidden workspace\" { move-window-to-scratchpad; }
    Mod+X     hotkey-overlay-title=\"Show / hide the hidden workspace\"        { toggle-scratchpad; }
}
$end"
apply_config "$user_kdl" "$(strip_block "$user_kdl")

$block
"

say "Done."
cat <<'EOF'
Log out and back in (or reboot) to start the new niri. Until then, the running
niri may show a config error about the two new binds; that is expected.

  Super+Alt+X   send the focused app to the hidden workspace (inside it: send it back)
  Super+X       show the hidden workspace on top of the current one / hide it again
  Inside it, everything works like a normal workspace (tiling, Super+A, moving, resizing).

Go back to Arch's niri:  bash install.sh --uninstall
EOF
