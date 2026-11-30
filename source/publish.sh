#!/usr/bin/env bash
# Usage: ./publish.sh 1.3.0 "What changed"
# Run from the source/ folder. Builds the exe, publishes it as the GitHub Release v<version>
# (exe + .sha256 attached), deletes older releases so only the newest can be downloaded,
# then points latest.json (what installed apps check) at the new release.
# The exe itself is never committed, so the repo stays small to clone.
set -euo pipefail
V="${1:?version}"; NOTES="${2:-}"
REPO="${TINYTWIN_REPO:-erimgiray/TinyTwin-Studio}"
REL="${TINYTWIN_REL_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
SRC="$(pwd)"
command -v gh >/dev/null || { echo "GitHub CLI (gh) not found" >&2; exit 1; }
# python3 can be the Windows Store stub; use the first interpreter that actually runs
PY=""; for c in python3 python py; do if "$c" -c "" >/dev/null 2>&1; then PY=$c; break; fi; done; [ -n "$PY" ] || { echo "Python not found" >&2; exit 1; }
./build.sh "$V"
SUM=$(cut -d' ' -f1 dist/TinyTwinStudio.exe.sha256)
SIZE=$(stat -c %s dist/TinyTwinStudio.exe)
GIT() { git -C "$REL" -c user.name="erimgiray" -c user.email="erimgiray@users.noreply.github.com" "$@"; }
TRAILER="Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"

# 1. Push the source this build came from, and tag the release on it
GIT add source
GIT diff --cached --quiet || GIT commit -qm "TinyTwin Studio $V source" -m "$TRAILER"
GIT push -q origin HEAD:main
gh release create "v$V" -R "$REPO" --target "$(GIT rev-parse HEAD)" --title "TinyTwin Studio $V" --notes "$NOTES" \
  "$SRC/dist/TinyTwinStudio.exe" "$SRC/dist/TinyTwinStudio.exe.sha256"

# 2. Only now point latest.json at it, so installed apps never see a version they can't download yet
$PY - "$V" "$NOTES" "$REPO" "$SUM" "$SIZE" > "$REL/latest.json" <<'PY'
import json, sys, datetime
v, notes, repo, s, size = sys.argv[1:]
print(json.dumps({"version": v, "notes": notes, "published": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
  "exe": {"url": f"https://github.com/{repo}/releases/download/v{v}/TinyTwinStudio.exe", "sha256": s, "size": int(size)}}, indent=2))
PY
GIT add latest.json
GIT commit -qm "Release TinyTwin Studio $V" -m "$TRAILER"
GIT push -q origin HEAD:main

# 3. Keep only the newest release; older ones are deleted together with their tags
gh release list -R "$REPO" --limit 100 --json tagName -q '.[].tagName' | while read -r t; do
  [ "$t" = "v$V" ] || gh release delete "$t" -R "$REPO" --yes --cleanup-tag
done
echo "published v$V"
