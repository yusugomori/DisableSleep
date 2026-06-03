# DisableSleep

A tiny macOS menu bar app to toggle system sleep on and off.

It lives in the menu bar and flips `pmset -a disablesleep` so your Mac stays
awake (lid open or closed, on AC) until you turn it back off — no need to
remember the `pmset` command or keep a Terminal window around.

## Screenshot

The menu bar icon shows the current state:

- `zzz` — sleep is **enabled** (normal behavior)
- `bolt.fill` — sleep is **disabled** (Mac stays awake)

Clicking it opens a small menu with the current status and a toggle.

## Requirements

- macOS 13.0 (Ventura) or later
- Apple Silicon (the build targets `arm64`)
- Swift toolchain (Xcode or the Command Line Tools)

## Build

```sh
./build.sh
```

This compiles `Sources/App.swift`, assembles `build/DisableSleep.app`, and
ad-hoc code-signs it.

## Run

```sh
open build/DisableSleep.app
```

To install it like a regular app:

```sh
cp -R build/DisableSleep.app /Applications/
```

The app runs as a menu bar accessory (`LSUIElement`), so it has no Dock icon
or main window.

## How it works

Toggling sleep requires admin rights, so the app runs

```sh
pmset -a disablesleep 0|1
```

via `osascript` with administrator privileges — macOS will prompt for your
password when you flip the toggle. The current state is read back with
`pmset -g` (shown there as `SleepDisabled`).

## License

[MIT](LICENSE)
