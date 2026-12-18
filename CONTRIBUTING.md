# Contributing

Bug reports, testing reports and pull requests are welcome.

## Reporting bugs

Use the bug report template. Always include `niri --version`, `pacman -Q niri-scratchpad`, how
many monitors you have, and the exact steps. Check first that the bug does not happen on Arch's
official `niri` (`bash install.sh --uninstall`); if it does, report it to
[niri](https://github.com/niri-wm/niri/issues) instead.

## Changing the patch

`scratchpad.patch` is a diff against the niri **v26.04** tag. To work on it:

```bash
git clone https://github.com/niri-wm/niri.git
cd niri
git checkout v26.04
git apply /path/to/niri-scratchpad/scratchpad.patch
# edit, then:
cargo +nightly fmt --all
cargo test --all --exclude niri-visual-tests
git diff > /path/to/niri-scratchpad/scratchpad.patch
```

Keep the existing tests passing, and add a test in `src/layout/tests.rs` for any behaviour you
change. Do not commit the niri checkout into this repository.

## Upstream niri

The goal is for this feature to land in niri itself
([niri-wm/niri#845](https://github.com/niri-wm/niri/issues/845)). niri has its own
[contribution rules](https://github.com/niri-wm/niri/blob/main/CONTRIBUTING.md), including a
policy that code, tests and PR text submitted there must be written by humans, not LLMs. Read
them before taking anything from this repository upstream.

## License

By contributing you agree that your contribution is licensed under GPL-3.0-or-later, the same
license as this project and niri.
