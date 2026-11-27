#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
[[ ${MSYSTEM:-} == UCRT64 ]] || { echo 'Use MSYS2 UCRT64.' >&2; exit 1; }
command -v makensis >/dev/null || { echo 'Install NSIS: pacman -S --needed mingw-w64-ucrt-x86_64-nsis' >&2; exit 1; }
# Build a fresh bundle so no previously-created vault can be included.
bash package-windows.sh
out=dist/SecureVault-X-v5.0-Portable
# Generated list includes only files actually installed, not future user vaults.
# Reject any unusual path syntax that could alter the installer instructions.
while IFS= read -r -d '' file; do
    rel=${file#"$out"/}
    if [[ $rel == *'"'* || $rel == *'$'* || $rel == *$'\n'* || $rel == *$'\r'* ]]; then echo 'Unsupported package filename' >&2; exit 1; fi
    printf '  Delete "$INSTDIR\\%s"\n' "${rel//\//\\}"
done < <(find "$out" -type f -print0) > dist/uninstall-files.nsh
while IFS= read -r -d '' dir; do
    [[ $dir != "$out" ]] || continue
    rel=${dir#"$out"/}
    if [[ $rel == *'"'* || $rel == *'$'* || $rel == *$'\n'* || $rel == *$'\r'* ]]; then echo 'Unsupported package dirname' >&2; exit 1; fi
    printf '  RMDir "$INSTDIR\\%s"\n' "${rel//\//\\}"
done < <(find "$out" -depth -type d -print0) >> dist/uninstall-files.nsh
makensis installer.nsi
printf '\nInstaller intended output: dist/SecureVault-X-v5.0-Setup.exe\nTest on clean Windows before distribution. Unsigned educational prototype.\n'
