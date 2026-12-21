#!/bin/sh
# Install the Wenmar Pro desktop app on a Mac (Apple silicon or Intel):
#   curl -fsSL https://app.wenmarpro.com/install-desktop.sh | sh
# It downloads the app from the newest desktop release, checks it against the release's
# SHA256SUMS, puts it in /Applications (or ~/Applications when that is not writable) and opens
# it. A file curl downloads is not quarantined, so the Mac does not ask to Open Anyway.
# Env:
#   WENMAR_DESKTOP_VERSION   version to install, e.g. 0.5.0 (default: the newest desktop release)
#   WENMAR_DOWNLOAD_URL      release downloads (default: GitHub releases of wenmar-pro/wenmar)
#   WENMAR_DESKTOP_MANIFEST  the desktop updater's manifest (default: desktop/latest.json there)
#   WENMAR_DESKTOP_DEST      the folder to put the app in (default: /Applications)
#   WENMAR_NO_OPEN           set to 1 to not open the app afterwards
# Source of truth: dist/github-releases-repo/ in the private wenmar repository.
set -eu

DOWNLOAD_URL="${WENMAR_DOWNLOAD_URL:-https://github.com/wenmar-pro/wenmar/releases}"
DOWNLOAD_URL="${DOWNLOAD_URL%/}"
MANIFEST_URL="${WENMAR_DESKTOP_MANIFEST:-https://raw.githubusercontent.com/wenmar-pro/wenmar/main/desktop/latest.json}"
DEST="${WENMAR_DESKTOP_DEST:-/Applications}"

die() { echo "install-desktop: $*" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] \
  || die "this installs the Mac app. Other computers: https://app.wenmarpro.com/apps"
# The release packages both Mac archs; this Mac takes the one matching its own.
case "$(uname -m)" in
  arm64 | aarch64) ASSET=wenmar-desktop-aarch64-apple-darwin.app.tar.gz; PLATFORM=macos-aarch64 ;;
  x86_64) ASSET=wenmar-desktop-x86_64-apple-darwin.app.tar.gz; PLATFORM=macos-x86_64 ;;
  *) die "Wenmar Pro needs a Mac with Apple silicon (M1 or newer) or an Intel processor" ;;
esac

if [ -n "${WENMAR_DESKTOP_VERSION:-}" ]; then
  VERSION="${WENMAR_DESKTOP_VERSION#v}"
else
  manifest="$(curl -fsSL "$MANIFEST_URL")" || die "could not read $MANIFEST_URL"
  VERSION="$(printf '%s\n' "$manifest" | sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  [ -n "$VERSION" ] || die "$MANIFEST_URL names no version"
  printf '%s' "$manifest" | grep -q "\"$PLATFORM\"" \
    || die "desktop-v$VERSION has no $PLATFORM package yet: try again after the next release"
fi
BASE="$DOWNLOAD_URL/download/desktop-v$VERSION"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

echo "Downloading Wenmar Pro $VERSION…"
curl -fsSL -o "$TMP/$ASSET" "$BASE/$ASSET" || die "could not download $BASE/$ASSET"
curl -fsSL -o "$TMP/SHA256SUMS" "$BASE/SHA256SUMS" || die "could not download $BASE/SHA256SUMS"
expected="$(grep "  $ASSET\$" "$TMP/SHA256SUMS" | cut -d ' ' -f 1)"
[ -n "$expected" ] || die "SHA256SUMS of desktop-v$VERSION does not list $ASSET"
actual="$(shasum -a 256 "$TMP/$ASSET" | cut -d ' ' -f 1)"
[ "$expected" = "$actual" ] || die "$ASSET does not match its checksum: not installed"

mkdir -p "$TMP/app"
tar -xzf "$TMP/$ASSET" -C "$TMP/app"
APP="$(find "$TMP/app" -maxdepth 1 -name '*.app' | head -n 1)"
[ -n "$APP" ] || die "$ASSET holds no .app"
NAME="$(basename "$APP")"

if ! { [ -d "$DEST" ] && [ -w "$DEST" ]; }; then
  DEST="$HOME/Applications"
  mkdir -p "$DEST"
fi
rm -rf "$DEST/$NAME"
mv "$APP" "$DEST/$NAME"
echo "Wenmar Pro $VERSION is in $DEST/$NAME"

if [ "${WENMAR_NO_OPEN:-}" != 1 ]; then
  open "$DEST/$NAME" || true
fi
