#!/bin/bash
# Porta in questo fork le novità del CablePeek originale (diegobruegger-prog/cablepeek):
#   1. scarica l'originale e riallinea il ramo main (che resta una copia esatta dell'originale)
#   2. unisce main nel ramo del fork (intel-support)
#   3. controlla che le parti del fork siano ancora a posto, le traduzioni italiane e la compilazione
#
# Uso:
#   ./scripts/aggiorna-da-originale.sh              aggiorna e controlla
#   ./scripts/aggiorna-da-originale.sh --controlli  solo i controlli (per esempio dopo aver risolto i conflitti)
#
# Remoti e rami: variabili qui sotto, sovrascrivibili dall'ambiente (es. FORK_BRANCH=altro ./scripts/...).
set -euo pipefail

UPSTREAM_REMOTE="${UPSTREAM_REMOTE:-origin}"       # diegobruegger-prog/cablepeek
FORK_REMOTE="${FORK_REMOTE:-zufolo441}"            # zufolo441/cablepeek
UPSTREAM_BRANCH="${UPSTREAM_BRANCH:-main}"
FORK_BRANCH="${FORK_BRANCH:-intel-support}"

cd "$(dirname "$0")/.."
ROOT="$PWD"

SOLO_CONTROLLI=0
case "${1:-}" in
    --controlli) SOLO_CONTROLLI=1 ;;
    "") ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Opzione sconosciuta: $1" >&2; exit 1 ;;
esac

version_of() {   # versione in build.sh di un riferimento git (o del file di lavoro con "-")
    if [ "$1" = "-" ]; then cat build.sh; else git show "$1:build.sh"; fi \
        | sed -n 's/.*CFBundleShortVersionString<\/key><string>\([^<]*\)<.*/\1/p'
}

# Cosa fare per ogni file in conflitto: le parti del fork da conservare.
hint() {
    case "$1" in
        build.sh) echo "tieni la versione del fork (vedi sotto), il bundle ID eu.zacware.CablePeek e la build universale (ciclo su ARCH + lipo)" ;;
        Sources/Update.swift) echo "tieni SEMPRE publicKey e indirizzi del fork (zufolo441/cablepeek): con quelli dell'originale l'app installerebbe le sue build solo Apple Silicon" ;;
        Sources/Hardware.swift) echo "unisci le modifiche dell'originale con le chiamate al ramo Intel (intelPorts, intelFinish, deviceSpeed, intel[…]), usbA in PortState/place e la riga case \"it\" in L()" ;;
        Sources/App.swift) echo "tieni i blocchi #if compiler(>=6.2) attorno a glassEffect, i link a zufolo441 (segnalazioni, caffè) e la riga Guide.addItem nel menu" ;;
        Sources/Strings.swift) echo "prendi la versione dell'originale (git checkout --theirs $1), poi traduci i testi nuovi in StringsIT.swift" ;;
        README.md|.github/FUNDING.yml) echo "tieni la versione del fork: git checkout --ours $1" ;;
        .gitignore) echo "unisci: tieni le righe del fork (!/scripts/, !/README.it.md, !/CHANGELOG*.md)" ;;
        *) echo "controlla a mano" ;;
    esac
}

if [ "$SOLO_CONTROLLI" = 0 ]; then
    if [ -n "$(git status --porcelain --untracked-files=no)" ] || [ -f "$(git rev-parse --git-dir)/MERGE_HEAD" ]; then
        echo "Ci sono modifiche non salvate o un merge in corso: fai prima commit (o git merge --abort)." >&2
        exit 1
    fi
    START_BRANCH=$(git branch --show-current)

    echo "▸ Scarico le novità dell'originale ($UPSTREAM_REMOTE)…"
    git fetch "$UPSTREAM_REMOTE"
    OLD=$(version_of "$UPSTREAM_BRANCH")
    NEW=$(version_of "$UPSTREAM_REMOTE/$UPSTREAM_BRANCH")

    if git merge-base --is-ancestor "$UPSTREAM_REMOTE/$UPSTREAM_BRANCH" "$FORK_BRANCH"; then
        echo "Il fork contiene già tutto l'originale (versione $NEW). Nulla da aggiornare."
        exit 0
    fi
    echo "  originale: $OLD → $NEW"
    git log --oneline "$UPSTREAM_BRANCH..$UPSTREAM_REMOTE/$UPSTREAM_BRANCH" | sed 's/^/    /'

    echo "▸ Riallineo $UPSTREAM_BRANCH all'originale…"
    git checkout -q "$UPSTREAM_BRANCH"
    if ! git merge -q --ff-only "$UPSTREAM_REMOTE/$UPSTREAM_BRANCH"; then
        git checkout -q "$START_BRANCH"
        echo "$UPSTREAM_BRANCH ha commit che l'originale non ha: deve restare una copia dell'originale. Sistemalo a mano." >&2
        exit 1
    fi
    if git remote | grep -qx "$FORK_REMOTE"; then
        read -r -p "Inviare $UPSTREAM_BRANCH aggiornato a $FORK_REMOTE? [s/N] " R
        [[ "$R" =~ ^[sS]$ ]] && git push -q "$FORK_REMOTE" "$UPSTREAM_BRANCH"
    fi

    echo "▸ Unisco $UPSTREAM_BRANCH in ${FORK_BRANCH}…"
    git checkout -q "$FORK_BRANCH"
    if ! git merge --no-edit -m "Merge CablePeek $NEW dall'originale" "$UPSTREAM_BRANCH"; then
        echo
        echo "✖ Conflitti da risolvere:"
        git diff --name-only --diff-filter=U | while read -r f; do
            echo "  • $f"
            echo "      $(hint "$f")"
        done
        echo
        echo "Versione da usare in build.sh: ${NEW}.1"
        echo "Risolvi, poi:  git add <file> && git commit --no-edit && ./scripts/aggiorna-da-originale.sh --controlli"
        echo "Per rinunciare:  git merge --abort"
        exit 1
    fi
fi

# ---------- Controlli ----------
echo
echo "▸ Controlli sulle parti del fork…"
PROBLEMI=0
ok()   { echo "  ✔ $1"; }
male() { echo "  ✖ $1"; PROBLEMI=1; }

UPSTREAM_VER=$(version_of "$UPSTREAM_BRANCH")
FORK_VER=$(version_of -)
if [[ "$FORK_VER" == "$UPSTREAM_VER".* ]]; then
    ok "versione $FORK_VER (originale $UPSTREAM_VER)"
else
    male "versione $FORK_VER in build.sh: per l'originale $UPSTREAM_VER usa ${UPSTREAM_VER}.1 (e aggiorna appVersion in docs/hugo.yaml e il CHANGELOG)"
fi
grep -q '<string>eu.zacware.CablePeek</string>' build.sh && ok "bundle ID eu.zacware.CablePeek" || male "build.sh: bundle ID diverso da eu.zacware.CablePeek"
grep -q 'lipo -create' build.sh && ok "build universale" || male "build.sh: manca la build universale (ciclo su ARCH + lipo)"

source scripts/pubblica.conf
grep -q "github.com/$APP_REPO/releases/latest/download" Sources/Update.swift \
    && ok "aggiornamenti da $APP_REPO" || male "Sources/Update.swift non scarica gli aggiornamenti da $APP_REPO"
if PUBLIC=$(swift scripts/firma-aggiornamento.swift pubblica 2>/dev/null); then
    grep -q "publicKey = \"$PUBLIC\"" Sources/Update.swift && ok "chiave pubblica uguale a quella del Portachiavi" \
        || male "Sources/Update.swift: publicKey diversa da quella del Portachiavi"
else
    echo "  – chiave del Portachiavi non disponibile su questo Mac: controllo della chiave saltato"
fi
grep -q 'case "it": return Italian.translate(en)' Sources/Hardware.swift && ok "italiano collegato in L()" || male "Sources/Hardware.swift: manca case \"it\" in L()"
grep -q 'intelPorts(&ports)' Sources/Hardware.swift && grep -q 'intelFinish(&ports' Sources/Hardware.swift && ok "ramo Intel in scan()" || male "Sources/Hardware.swift: scan() non chiama più intelPorts/intelFinish (vedi Intel.swift)"
grep -q 'if let usbA { return "USB-A' Sources/Hardware.swift && ok "nome delle porte USB-A" || male "Sources/Hardware.swift: manca usbA in PortState/place (vedi Intel.swift)"
grep -q 'deviceName(e) ?? L(' Sources/Hardware.swift && ok "nome dei dispositivi senza nome" || male "Sources/Hardware.swift: il nome del dispositivo non usa più deviceName(e) (vedi Intel.swift)"
GLASS=$(cat Sources/*.swift | grep -c 'glassEffect(' || true)
GATES=$(cat Sources/*.swift | grep -c '#if compiler(>=6.2)' || true)
[ "$GLASS" -le "$GATES" ] && ok "glassEffect protetto per Xcode 16 ($GLASS)" \
    || male "$GLASS glassEffect ma $GATES #if compiler(>=6.2): racchiudi i nuovi, o con Xcode 16 non compila"
grep -q 'Guide.addItem(to: m, target: self)' Sources/App.swift && ok "voce di menu della guida" || male "Sources/App.swift: manca Guide.addItem(to: m, target: self) nel menu (vedi Guide.swift)"
grep -q 'buymeacoffee.com/zufolo441' Sources/App.swift && ok "caffè a zufolo441" || male "Sources/App.swift: il link del caffè non è più zufolo441"
grep -q 'github.com/zufolo441/cablepeek/issues' Sources/App.swift && ok "segnalazioni su zufolo441/cablepeek" || male "Sources/App.swift: le segnalazioni non vanno più a zufolo441/cablepeek"

echo
echo "▸ Traduzioni italiane…"
python3 scripts/controlla-traduzioni.py | sed 's/^/  /' || PROBLEMI=1

echo
echo "▸ Compilazione…"
if ./build.sh >/dev/null 2>&1; then
    ok "compila ($(lipo -archs CablePeek.app/Contents/MacOS/CablePeek))"
    echo "  Porte viste ora:"
    CablePeek.app/Contents/MacOS/CablePeek --dump | sed 's/^/    /'
else
    male "non compila: lancia ./build.sh per vedere gli errori"
fi

echo
if [ "$PROBLEMI" = 0 ]; then
    echo "✔ Tutto a posto. Prossimi passi: prova l'app su un Mac Intel, aggiorna CHANGELOG.md/CHANGELOG.it.md"
    echo "  (\"Basata su CablePeek $UPSTREAM_VER\"), poi git push $FORK_REMOTE $FORK_BRANCH e ./scripts/pubblica.sh --prova"
else
    echo "✖ Sistema i punti segnati, fai commit e rilancia:  ./scripts/aggiorna-da-originale.sh --controlli"
    exit 1
fi
