#!/bin/bash
# Recolle l'installateur, vérifie qu'il est intact, puis crée la version sur GitHub.
set -euo pipefail
V=$(cat version.txt); [[ "$V" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Version incorrecte"; exit 1; }
F="Stryx-Studio-Installation-$V.exe"; cat morceaux/part-* > "$F"; echo "$(cat sha256.txt)  $F" | sha256sum -c -
[ -n "${ESSAI:-}" ] && exit 0
if gh release view "v$V" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then echo "La version $V est déjà publiée." | tee -a "$GITHUB_STEP_SUMMARY"; exit 0; fi
gh release create "v$V" "$F" --repo "$GITHUB_REPOSITORY" --target main --title "Stryx Studio $V" --notes-file nouveautes.md --latest
echo "Version $V publiée." >> "$GITHUB_STEP_SUMMARY"
