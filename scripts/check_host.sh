#!/bin/sh
# Reusable host regressions. No phone socket, mirror window or real clipboard.
set -eu
cd "$(dirname "$0")/.."
# The AX/MCP code needs Python 3.11+ (asyncio.timeout). Check python3 on PATH
# rather than taking an interpreter variable: the tests start python3 children too.
if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>/dev/null; then
  echo "check_host: python3 must be Python 3.11+; found: $(python3 --version 2>&1 || echo none)" >&2
  echo "check_host: put a newer python3 first on PATH, e.g. PATH=\"/path/to/venv/bin:\$PATH\" make check-host" >&2
  exit 2
fi
python3 scripts/test_ax.py
python3 scripts/test_mcp.py
python3 scripts/test_interface_contract.py
python3 scripts/test_support.py
python3 scripts/test_device_features.py
python3 scripts/test_update_host_only.py
python3 scripts/test_release.py
sh scripts/test_bounded_sender.sh
zsh scripts/test_smoke_matrix.sh
zsh -n bin/ipb completions/_ipb scripts/smoke_matrix.sh
ruby -c Formula/ipb.rb

out="$(mktemp -d "${TMPDIR:-/tmp}/ipb-host-tests.XXXXXX")"
trap 'rm -rf "$out"' EXIT
clang -std=c11 -Wall -Wextra -Werror scripts/test_keyboard_input.c -o "$out/keyboard"
"$out/keyboard"
clang -fobjc-arc -fblocks -framework Foundation scripts/test_display_geometry.m -o "$out/geometry"
"$out/geometry"
clang -fobjc-arc -fblocks -framework Foundation scripts/test_device_control.m -o "$out/device-control"
"$out/device-control"
build/test-input-reports
build/test-mirror-keyboard
