//! Howl in a window: the app is the library (`lib.rs`).
#![cfg_attr(windows, windows_subsystem = "windows")]

fn main() {
    howl::run();
}
