#!/usr/bin/env bash
# Builds the watch face or runs its Monkey C unit tests with the local Connect IQ SDK.
#   scripts/ciq.sh build   -> bin/selftopo.prg (debug build)
#   scripts/ciq.sh release -> bin/selftopo-release.prg (release build for the watch, -r leaves out debug-only code)
#   scripts/ciq.sh test    -> runs Run No Evil in the simulator, output in test-results/ciq.txt
#   scripts/ciq.sh run     -> builds and opens the face in the simulator
#   scripts/ciq.sh demo S  -> opens the face with the fixed demo state S (test/DemoStates.mc),
#                             or the colour strip for S = palette; app "Selftopo Demo"
# CIQ_SDK overrides the SDK folder, CIQ_KEY the developer key (default ~/.ciq/developer_key.der).
set -euo pipefail

DEVICE=fenix7
SDK="${CIQ_SDK:-$(cat "$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg" 2>/dev/null || true)}"
KEY="${CIQ_KEY:-$HOME/.ciq/developer_key.der}"
cd "$(dirname "$0")/.."

[ -x "$SDK/bin/monkeyc" ] || { echo "Connect IQ SDK not found. Install it with the SDK Manager or set CIQ_SDK." >&2; exit 1; }
[ -f "$KEY" ] || { echo "Developer key $KEY not found. See README, section Build and test the watch face." >&2; exit 1; }

simulator() {
  pgrep -f ConnectIQ.app >/dev/null || { open "$SDK/bin/ConnectIQ.app"; sleep 8; }
}

case "${1:-}" in
  build)
    "$SDK/bin/monkeyc" -f monkey.jungle -d "$DEVICE" -y "$KEY" -o bin/selftopo.prg -w -l 3
    ;;
  release)
    "$SDK/bin/monkeyc" -f monkey.jungle -d "$DEVICE" -y "$KEY" -o bin/selftopo-release.prg -w -l 3 -r
    ;;
  test)
    "$SDK/bin/monkeyc" -f monkey.jungle -d "$DEVICE" -y "$KEY" --unit-test -o bin/test.prg -w -l 3
    simulator
    mkdir -p test-results
    # monkeydo exits non-zero even when every test passes; the summary line decides.
    "$SDK/bin/monkeydo" bin/test.prg "$DEVICE" -t | tee test-results/ciq.txt || true
    grep -q '^PASSED' test-results/ciq.txt
    ;;
  run)
    "$0" build
    simulator
    "$SDK/bin/monkeydo" bin/selftopo.prg "$DEVICE"
    ;;
  demo)
    state="${2:-all}"
    [ "$state" = palette ] || grep -q "\"$state\"" test/DemoStates.mc || { echo "Unknown demo state: $state" >&2; exit 2; }
    mkdir -p bin/demo
    printf 'const DEMO_STATE = "%s";\n' "$state" > bin/demo/State.mc
    "$SDK/bin/monkeyc" -f demo.jungle -d "$DEVICE" -y "$KEY" -o bin/demo.prg -w -l 3
    simulator
    "$SDK/bin/monkeydo" bin/demo.prg "$DEVICE"
    ;;
  *)
    echo "Usage: scripts/ciq.sh build|release|test|run|demo [state]" >&2
    exit 2
    ;;
esac
