#!/usr/bin/env python3
"""Confronta i testi dell'interfaccia con la traduzione italiana (Sources/StringsIT.swift).

I testi dell'app sono le chiamate L("tedesco", "inglese", "cinese") nei sorgenti: conta il testo inglese,
con %@ al posto di ogni valore \\(…), come in StringsIT.swift.

Uso:  python3 scripts/controlla-traduzioni.py      (esce con codice 1 se manca qualche traduzione)
"""
import glob
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SOURCES = os.path.join(ROOT, "Sources")
ITALIAN = os.path.join(SOURCES, "StringsIT.swift")


def read_string(s, i):
    """Legge una stringa Swift che inizia in s[i] == '"'; restituisce (testo con %@, indice dopo la stringa)."""
    assert s[i] == '"'
    i += 1
    out = ""
    while True:
        c = s[i]
        if c == "\\" and s[i + 1] == "(":
            depth, j = 1, i + 2
            while depth:
                depth += {"(": 1, ")": -1}.get(s[j], 0)
                j += 1
            out += "%@"
            i = j
        elif c == "\\":
            out += s[i:i + 2]
            i += 2
        elif c == '"':
            return out, i + 1
        else:
            out += c
            i += 1


def ui_texts():
    texts = []
    for path in sorted(glob.glob(os.path.join(SOURCES, "*.swift"))):
        name = os.path.basename(path)
        if name.startswith("Strings"):
            continue
        src = open(path, encoding="utf-8").read()
        for m in re.finditer(r'\bL\(\s*"', src):
            _, i = read_string(src, m.end() - 1)    # tedesco
            i = src.index('"', i)
            en, _ = read_string(src, i)              # inglese
            if en not in [t for t, _ in texts]:
                line = src.count("\n", 0, m.start()) + 1
                texts.append((en, f"{name}:{line}"))
    return texts


def italian_keys():
    src = open(ITALIAN, encoding="utf-8").read()
    body = src[src.index("table: [(String, String)] = ["):]
    body = body[:body.index("\n    ]")]
    keys = []
    for m in re.finditer(r'\(\s*"', body):
        key, _ = read_string(body, m.end() - 1)
        keys.append(key)
    return keys


def main():
    texts = ui_texts()
    keys = set(italian_keys())
    missing = [(t, where) for t, where in texts if t not in keys]
    unused = sorted(keys - {t for t, _ in texts})
    print(f"Testi dell'interfaccia: {len(texts)} · tradotti in italiano: {len(texts) - len(missing)}")
    if missing:
        print("\nDa tradurre in Sources/StringsIT.swift (ora compaiono in inglese):")
        for t, where in missing:
            print(f'  ("{t}", ""),    // {where}')
    if unused:
        print("\nTraduzioni non più usate (testo cambiato o tolto dall'originale, si possono eliminare):")
        for t in unused:
            print(f'  "{t}"')
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
