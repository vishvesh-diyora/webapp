#!/bin/bash
# Serve an exported template ZIP (from Save) on http://localhost:8080
set -e
ZIP="${1:?Usage: ./tool/run_downloaded_template.sh /path/to/your-site-website.zip}"
WORKDIR="${HOME}/.webapp-local-sites"
mkdir -p "$WORKDIR"
BASENAME="$(basename "$ZIP" .zip)"
TARGET="$WORKDIR/$BASENAME"
rm -rf "$TARGET"
mkdir -p "$TARGET"
unzip -q -o "$ZIP" -d "$TARGET"
if [[ ! -f "$TARGET/serve_local.py" ]]; then
  echo "Error: serve_local.py missing — re-export from the app (Save button)."
  exit 1
fi
cp -f "$(dirname "$0")/serve_export_site.py" "$TARGET/serve_local.py" 2>/dev/null || true
cd "$TARGET"
IP="$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || true)"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Mac:     http://127.0.0.1:8080"
if [[ -n "$IP" ]]; then
  echo "  iPhone:  http://${IP}:8080   ← type this in Safari"
  echo "  Admin:   http://${IP}:8080/admin"
else
  echo "  iPhone:  http://YOUR_MAC_IP:8080  (run: ipconfig getifaddr en0)"
fi
echo "  Folder:  $TARGET"
echo "  Press Ctrl+C to stop."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
exec python3 serve_local.py