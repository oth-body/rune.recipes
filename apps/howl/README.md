# Howl

A small full-quality audio recorder with a waveform editor. Record from any
input at full quality, see the waveform as it lands, trim it and save a WAV. A
Rune app for macOS and Linux.

![Howl's window: a mono voice take with a pause in the middle, the transport, level meters and the input](docs/still.png)

## Build

```sh
cargo run                 # a debug build
cargo run -- take.wav     # opens a file
```

On Linux, `cpal` needs ALSA's development headers (and `pkg-config`):

```sh
# Debian / Ubuntu
sudo apt install libasound2-dev pkg-config
# Fedora
sudo dnf install alsa-lib-devel
# Arch
sudo pacman -S alsa-lib
```

`cargo run -- --probe` checks the sound card and the WAV code without opening a
window.

## Install on Linux

```sh
scripts/install-linux.sh            # ~/.local: bin, icon and desktop entry
PREFIX=/usr/local scripts/install-linux.sh   # a system-wide copy (sudo)
```

It builds the release binary and installs the `.desktop` entry and icon, so
Howl opens WAV files from the file manager and shows up in the app launcher.

Linux releases are packaged from the repository root:

```sh
release/linux.sh howl     # dist/release/howl/<version>/Howl-<version>-linux-<arch>.tar.gz
```

The tarball holds the release binary, the desktop entry, the icon and an
`install.sh`; it is published as a GitHub release (`howl-v<version>`).

## Keys

| Key | What it does |
| --- | --- |
| Space | Play the selection, or from the playhead; stop |
| R / ⇧Space | Record (over the selection, or from the playhead) |
| L | Loop |
| = / - / \ | Zoom in / out / fit |
| ← / → | Nudge the playhead |
| ⌘/Ctrl + N, O, S, ⇧S | New, open, save, save as |
| ⌘/Ctrl + Z, ⇧Z | Undo, redo |
| ⌘/Ctrl + A, T | Select all, crop to selection |
| ⌫ / Delete | Delete the selection |
| Home / End | Go to start / end |

## Web

`web/` builds the app for the browser (wasm32 + WebGPU) for its live instance on
rune.recipes: the input is simulated there. See the repository's
[site README](../../site/README.md).
