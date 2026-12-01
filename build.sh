#!/bin/zsh
# Builds "Time Clock.app" into ./build. Pass --install to copy it to ~/Applications.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release
APP="build/Time Clock.app"
mkdir -p build
scripts/make-app.sh "$(swift build -c release --show-bin-path)/TimeClock" "$APP" "$(git describe --tags --always 2>/dev/null || echo dev)"
echo "Built $APP"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x TimeClock 2>/dev/null || true
  mkdir -p "$HOME/Applications"
  rm -rf "$HOME/Applications/Time Clock.app"
  cp -R "$APP" $HOME/Applications/
  open "$HOME/Applications/Time Clock.app"
  echo "Installed to $HOME/Applications and launched"
fi
