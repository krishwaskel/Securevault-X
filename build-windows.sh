#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
if [[ "${MSYSTEM:-}" != UCRT64 ]]; then
  echo 'Open the MSYS2 UCRT64 terminal, not PowerShell or the MSYS terminal.' >&2
  exit 1
fi
if [[ "${1:-}" == --install ]]; then
  pacman -S --needed mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-gtk4 mingw-w64-ucrt-x86_64-openssl mingw-w64-ucrt-x86_64-pkgconf mingw-w64-ucrt-x86_64-curl mingw-w64-ucrt-x86_64-json-c make
fi
pkg-config --modversion gtk4
pkg-config --modversion openssl
pkg-config --modversion libcurl
pkg-config --modversion json-c
make clean
make test
make cli
make all
printf '\nBuild complete. Run: ./SecureVaultX.exe\nCLI fallback: ./SecureVaultX-cli.exe\n'
