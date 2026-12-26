#!/bin/bash
# Crea nella cartella dist/:
#   CablePeek-<versione>.dmg      finestra con l'app e il collegamento ad Applicazioni
#   CablePeek-<versione>.pkg      installa l'app in /Applications
#   CablePeek-update.zip          l'app per l'aggiornamento automatico
#   update.json                   versione e firma Ed25519 dello zip
#
# Uso:  ./scripts/crea-distribuzione.sh
#
# La versione è quella in build.sh (CFBundleShortVersionString).
# La firma degli aggiornamenti usa la chiave nel Portachiavi: vedi scripts/firma-aggiornamento.swift.
#
# Firma opzionale (servono i certificati "Developer ID" dell'Apple Developer Program):
#   build.sh usa da solo un certificato "Developer ID Application" se è nel Portachiavi.
#   DEVELOPER_ID_INSTALLER="Developer ID Installer: Nome (TEAMID)"
#   NOTARY_PROFILE="profilo-creato-con-notarytool"   (xcrun notarytool store-credentials)
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$PWD"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
APP_NAME="CablePeek"

# Prima di compilare: senza chiave non si può firmare l'aggiornamento.
PUBLIC=$(swift "$ROOT/scripts/firma-aggiornamento.swift" pubblica)
if ! grep -q "publicKey = \"$PUBLIC\"" "$ROOT/Sources/Update.swift"; then
    echo "La chiave pubblica in Sources/Update.swift non corrisponde a quella del Portachiavi ($PUBLIC)." >&2
    exit 1
fi

echo "▸ Compilazione (universale: Apple Silicon + Intel)…"
rm -rf "$BUILD" "$ROOT/$APP_NAME.app"
"$ROOT/build.sh"

SRC_APP="$ROOT/$APP_NAME.app"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$SRC_APP/Contents/Info.plist")
ARCHS=$(lipo -archs "$SRC_APP/Contents/MacOS/$APP_NAME")
[[ "$ARCHS" == *x86_64* && "$ARCHS" == *arm64* ]] || { echo "Il binario non è universale ($ARCHS)." >&2; exit 1; }

mkdir -p "$BUILD" "$DIST"
APP="$BUILD/$APP_NAME.app"
ditto "$SRC_APP" "$APP"
DMG="$DIST/$APP_NAME-$VERSION.dmg"
PKG="$DIST/$APP_NAME-$VERSION.pkg"
ZIP="$DIST/$APP_NAME-update.zip"
FEED="$DIST/update.json"
rm -f "$DIST"/*.dmg "$DIST"/*.pkg "$ZIP" "$FEED"

# ---------- DMG: finestra con l'app e il collegamento ad Applicazioni ----------
echo "▸ Creazione DMG…"
STAGE="$BUILD/dmg"
mkdir -p "$STAGE"
ditto "$APP" "$STAGE/$APP_NAME.app"
ln -s /Applications "$STAGE/Applicazioni"
hdiutil create -volname "$APP_NAME" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG" -quiet

# ---------- PKG: installa l'app in /Applications ----------
echo "▸ Creazione PKG…"
PKGROOT="$BUILD/pkgroot"
mkdir -p "$PKGROOT/Applications"
ditto "$APP" "$PKGROOT/Applications/$APP_NAME.app"
COMPONENTS="$BUILD/components.plist"
pkgbuild --analyze --root "$PKGROOT" "$COMPONENTS" >/dev/null
# Evita che l'installer "sposti" l'aggiornamento su altre copie dell'app.
/usr/libexec/PlistBuddy -c "Set :0:BundleIsRelocatable false" "$COMPONENTS" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :0:BundleIsRelocatable bool false" "$COMPONENTS"
pkgbuild --root "$PKGROOT" --component-plist "$COMPONENTS" \
    --identifier "eu.zacware.CablePeek.pkg" --version "$VERSION" --install-location / \
    ${DEVELOPER_ID_INSTALLER:+--sign "$DEVELOPER_ID_INSTALLER" --timestamp} \
    "$PKG" >/dev/null

# ---------- Notarizzazione (solo con firma Developer ID) ----------
if [ -n "${NOTARY_PROFILE:-}" ]; then
    for f in "$DMG" "$PKG"; do
        echo "▸ Notarizzazione $(basename "$f")…"
        xcrun notarytool submit "$f" --keychain-profile "$NOTARY_PROFILE" --wait
        xcrun stapler staple "$f"
    done
fi

# ---------- Aggiornamento automatico: zip firmato + update.json ----------
# L'app scarica update.json e CablePeek-update.zip da releases/latest e installa solo se la firma è valida.
echo "▸ Creazione e firma dell'aggiornamento…"
ditto -c -k --keepParent "$APP" "$ZIP"
SIG=$(swift "$ROOT/scripts/firma-aggiornamento.swift" firma "$ZIP")
printf '{"version": "%s", "sig": "%s"}\n' "$VERSION" "$SIG" > "$FEED"

echo
echo "✔ Fatto ($ARCHS):"
ls -lh "$DMG" "$PKG" "$ZIP" "$FEED" | awk '{print "  " $5 "  " $9}'
