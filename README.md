# Time Clock

A macOS menu bar app that tracks working time with a single Start/Stop toggle and keeps
one row per day in a CSV file: the summed time the clock ran that day, in hours to one
decimal.

```
date,hours
2026-12-01,8.3
2026-12-02,1.0
```

While the clock runs, the menu bar shows today's total, so a stop and a new start carry on
from where the day stands.

## Install

Requires macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`).

```sh
brew tap gianhiltbrunner/time-clock https://github.com/gianhiltbrunner/time-clock
brew install time-clock
time-clock                     # starts the app
```

Homebrew builds the app from source on your machine, so macOS does not block it as an
unsigned download. To have it in Launchpad and Spotlight:

```sh
ln -sf "$(brew --prefix)/opt/time-clock/Time Clock.app" ~/Applications/
```

To start it at login, add it under System Settings → General → Login Items.

Update with `brew upgrade time-clock`.

## How it works

- **File**: `~/Documents/time-clock.csv`, created on the first stop. Each stop adds the
  session to the row of its day; rows stay sorted by date. *Open CSV* and *Show CSV in
  Finder* are in the menu.
- **Rounding**: the file holds one decimal. The app keeps the exact total of the current
  day in its preferences, so many short sessions lose no time to rounding. A row you edit
  by hand wins over that exact total.
- **Midnight**: a session that runs past midnight is split between the two days.
- **Quit or restart**: the start time of a running clock is kept in the app's preferences
  (`defaults read io.github.gianhiltbrunner.time-clock`), so the session continues after a
  relaunch.
- **Write errors**: if the CSV cannot be written, the clock keeps running and the menu
  shows the error, so no time is lost.
- **Sleep**: time while the Mac sleeps with the clock running counts.
- **Editing by hand**: the file is plain CSV; edit a day's hours or add past days, and the
  app adds to them on the next stop.

## Build from a checkout

```sh
./build.sh             # builds build/Time Clock.app
./build.sh --install   # also copies it to ~/Applications and starts it
./test.sh              # runs the tests
```

`test.sh` exists because with the Command Line Tools alone (no Xcode), SwiftPM does not
find the Swift Testing macro plugin; the script passes its folder to the compiler.

The icon is drawn by `scripts/make-icon.swift`:

```sh
swift scripts/make-icon.swift clock.fill 4F8DF7 2457D6 Resources/AppIcon.icns
```

## License

MIT
