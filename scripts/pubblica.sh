#!/bin/bash
# Pubblica una nuova versione di CablePeek (build universale, Intel + Apple Silicon):
#   1. crea DMG, PKG e aggiornamento firmato (scripts/crea-distribuzione.sh)
#   2. crea la release vX.Y.Z su GitHub (APP_REPO) e vi allega DMG, PKG, CablePeek-update.zip e update.json
#   3. aggiorna Casks/<CASK_NAME>.rb nel tap Homebrew (TAP_REPO)
#
# Uso:
#   ./scripts/pubblica.sh            pubblica (chiede conferma prima di inviare)
#   ./scripts/pubblica.sh --prova    prepara tutto e mostra cosa farebbe, senza pubblicare
#   ./scripts/pubblica.sh --note "Testo delle novità"
#
# La versione è quella in build.sh (CFBundleShortVersionString); tienila allineata ad appVersion in docs/hugo.yaml.
# Requisiti: GitHub CLI installato e autenticato ->  brew install gh && gh auth login
# Configurazione: scripts/pubblica.conf
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$PWD"

PROVA=0
NOTE=""
while [ $# -gt 0 ]; do
    case "$1" in
        --prova) PROVA=1 ;;
        --note) shift; NOTE="${1:-}" ;;
        -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
        *) echo "Opzione sconosciuta: $1" >&2; exit 1 ;;
    esac
    shift
done

# ---------- Configurazione ----------
source "$ROOT/scripts/pubblica.conf"
if [[ "${TAP_REPO#*/}" != homebrew-* ]]; then
    echo "Il nome del repository del tap deve iniziare con \"homebrew-\" (ora: $TAP_REPO)." >&2
    exit 1
fi
TAP_OWNER="${TAP_REPO%%/*}"
TAP_SHORT="${TAP_REPO#*/homebrew-}"
# L'app scarica gli aggiornamenti da APP_REPO: se l'indirizzo nel codice è un altro, non li troverebbe mai.
if ! grep -q "github.com/$APP_REPO/releases/latest/download" "$ROOT/Sources/Update.swift"; then
    echo "Sources/Update.swift non scarica gli aggiornamenti da $APP_REPO: correggi l'indirizzo o APP_REPO." >&2
    exit 1
fi

# ---------- Controlli su gh ----------
if [ "$PROVA" = 0 ]; then
    if ! command -v gh >/dev/null; then
        echo "GitHub CLI non trovato. Installa con:  brew install gh && gh auth login" >&2
        exit 1
    fi
    gh auth status >/dev/null 2>&1 || { echo "gh non è autenticato. Esegui:  gh auth login" >&2; exit 1; }
    gh repo view "$APP_REPO" >/dev/null || { echo "Repository $APP_REPO non raggiungibile." >&2; exit 1; }
    gh repo view "$TAP_REPO" >/dev/null || { echo "Repository $TAP_REPO non raggiungibile." >&2; exit 1; }
fi

# ---------- Commit da cui si pubblica ----------
# Il tag della release va su questo commit: senza --target, gh lo creerebbe sul ramo principale del repo
# (main, che è la copia dell'originale) e il tag e il "Source code" della release non conterrebbero il fork.
COMMIT=$(git rev-parse HEAD)
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "⚠︎ Ci sono modifiche senza commit: la build le include, il tag $COMMIT no."
    [ "$PROVA" = 1 ] || { read -r -p "Continuare lo stesso? [s/N] " R; [[ "$R" =~ ^[sS]$ ]] || exit 1; }
fi
APP_REMOTE=$(git remote -v | awk -v r="github.com[/:]$APP_REPO(\\\\.git)?$" '$2 ~ r {print $1; exit}')
if [ "$PROVA" = 0 ]; then
    [ -n "$APP_REMOTE" ] || { echo "Nessun remoto git punta a $APP_REPO." >&2; exit 1; }
    git fetch -q "$APP_REMOTE"
    if ! git branch -r --contains "$COMMIT" | grep -q " $APP_REMOTE/"; then
        echo "Il commit $(git rev-parse --short HEAD) non è ancora su $APP_REPO: fai prima  git push $APP_REMOTE $(git branch --show-current)" >&2
        exit 1
    fi
fi

# ---------- 1. Build ----------
"$ROOT/scripts/crea-distribuzione.sh"

APP="$ROOT/build/CablePeek.app"
plist() { /usr/libexec/PlistBuddy -c "Print $1" "$APP/Contents/Info.plist"; }
VERSION=$(plist CFBundleShortVersionString)
BUNDLE_ID=$(plist CFBundleIdentifier)
MIN_MACOS=$(plist LSMinimumSystemVersion)
TAG="v$VERSION"
DMG="$ROOT/dist/CablePeek-$VERSION.dmg"
PKG="$ROOT/dist/CablePeek-$VERSION.pkg"
ZIP="$ROOT/dist/CablePeek-update.zip"
FEED="$ROOT/dist/update.json"
SHA256=$(shasum -a 256 "$DMG" | awk '{print $1}')

DOC_VERSION=$(sed -n 's/^ *appVersion: *"\(.*\)".*/\1/p' "$ROOT/docs/hugo.yaml")
if [ "$DOC_VERSION" != "$VERSION" ]; then
    echo "⚠︎ La guida descrive la versione $DOC_VERSION, l'app è la $VERSION: aggiorna appVersion in docs/hugo.yaml."
fi

if [ "$PROVA" = 0 ] && gh release view "$TAG" --repo "$APP_REPO" >/dev/null 2>&1; then
    echo "La release $TAG esiste già su $APP_REPO: aumenta la versione in build.sh prima di pubblicare." >&2
    exit 1
fi

# Versione minima di macOS nel formato dei cask
case "${MIN_MACOS%%.*}" in
    13) MACOS_SYM=":ventura" ;;
    14) MACOS_SYM=":sonoma" ;;
    15) MACOS_SYM=":sequoia" ;;
    26|27) MACOS_SYM=":tahoe" ;;
    *)  MACOS_SYM=":sonoma" ;;
esac

# ---------- 2. Cask ----------
CASK_FILE="$ROOT/dist/$CASK_NAME.rb"
cat > "$CASK_FILE" <<EOF
cask "$CASK_NAME" do
  version "$VERSION"
  sha256 "$SHA256"

  url "https://github.com/$APP_REPO/releases/download/v#{version}/CablePeek-#{version}.dmg"
  name "CablePeek"
  desc "Shows USB-C link speed and charging power next to the port (Intel and Apple Silicon)"
  homepage "https://github.com/$APP_REPO"

  # L'app si aggiorna da sola dalle release di $APP_REPO.
  auto_updates true
  depends_on macos: $MACOS_SYM

  app "CablePeek.app"

  uninstall quit: "$BUNDLE_ID"

  zap trash: "~/Library/Preferences/$BUNDLE_ID.plist"

  caveats <<~EOS
    CablePeek is not signed with a Developer ID: if macOS blocks it on first launch, open
    System Settings › Privacy & Security and click Open Anyway.
  EOS
end
EOF

[ -n "$NOTE" ] || NOTE="CablePeek $VERSION (Intel + Apple Silicon)"

echo
echo "Versione:  $VERSION  (tag $TAG sul commit $(git rev-parse --short HEAD), $(git branch --show-current))"
echo "Release:   https://github.com/$APP_REPO/releases/tag/$TAG"
echo "Allegati:  $(basename "$DMG"), $(basename "$PKG"), $(basename "$ZIP"), $(basename "$FEED")"
echo "Cask:      $TAP_REPO › Casks/$CASK_NAME.rb  (sha256 $SHA256)"
echo "Install.:  brew install --cask $TAP_OWNER/$TAP_SHORT/$CASK_NAME"
echo

if [ "$PROVA" = 1 ]; then
    echo "Modalità prova: nulla è stato pubblicato. Cask generato in dist/$CASK_NAME.rb:"
    echo "----------------------------------------"
    cat "$CASK_FILE"
    echo "----------------------------------------"
    echo "update.json: $(cat "$FEED")"
    exit 0
fi

read -r -p "Pubblicare? [s/N] " RISPOSTA
[[ "$RISPOSTA" =~ ^[sS]$ ]] || { echo "Annullato."; exit 0; }

# ---------- 3. Release su GitHub ----------
# --latest: l'aggiornamento automatico legge i file da releases/latest.
echo "▸ Creazione della release ${TAG}…"
gh release create "$TAG" "$DMG" "$PKG" "$ZIP" "$FEED" \
    --repo "$APP_REPO" --title "CablePeek $VERSION" --notes "$NOTE" --latest --target "$COMMIT"

# Il DMG deve essere scaricabile prima di aggiornare il cask.
URL="https://github.com/$APP_REPO/releases/download/$TAG/CablePeek-$VERSION.dmg"
REMOTE_SHA=$(curl -fsSL "$URL" | shasum -a 256 | awk '{print $1}')
if [ "$REMOTE_SHA" != "$SHA256" ]; then
    echo "Il DMG scaricato da GitHub non corrisponde (sha256 $REMOTE_SHA). Cask NON aggiornato." >&2
    exit 1
fi

# ---------- 4. Aggiornamento del tap ----------
echo "▸ Aggiornamento di Casks/${CASK_NAME}.rb in ${TAP_REPO}…"
CASK_PATH="Casks/$CASK_NAME.rb"
EXISTING_SHA=$(gh api "repos/$TAP_REPO/contents/$CASK_PATH" --jq .sha 2>/dev/null || true)
ARGS=(-X PUT "repos/$TAP_REPO/contents/$CASK_PATH"
      -f message="$CASK_NAME $VERSION"
      -f content="$(base64 < "$CASK_FILE")")
[ -n "$EXISTING_SHA" ] && ARGS+=(-f sha="$EXISTING_SHA")
gh api "${ARGS[@]}" >/dev/null

echo
echo "✔ Pubblicato CablePeek $VERSION"
echo "  Gli utenti installano con:  brew install --cask $TAP_OWNER/$TAP_SHORT/$CASK_NAME"
echo "  e aggiornano con:          brew upgrade --cask $CASK_NAME (o lascia fare all'app)"
