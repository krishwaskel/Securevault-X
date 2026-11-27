#!/usr/bin/env bash
# Run only on Windows in the MSYS2 UCRT64 environment. Builds a folder, not a single static executable.
set -euo pipefail
cd -- "$(dirname -- "$0")"
[[ ${MSYSTEM:-} == UCRT64 ]] || { echo 'Use MSYS2 UCRT64.' >&2; exit 1; }
bash build-windows.sh
prefix=/ucrt64
out=dist/SecureVault-X-v5.0-Portable
# Never overwrite a previous package: it might contain a vault.
[[ ! -e $out ]] || { echo "Move the existing $out directory aside first (it may contain a vault)." >&2; exit 1; }
mkdir -p "$out"
cp SecureVaultX.exe SecureVaultX-cli.exe "$out/"
cp -r assets "$out/"
# Some OpenSSL-based curl builds need a CA bundle at a portable path.
for ca in "$prefix/ssl/certs/ca-bundle.crt" "$prefix/etc/ssl/certs/ca-bundle.crt" /etc/ssl/certs/ca-bundle.crt; do
    if [[ -f $ca ]]; then cp "$ca" "$out/ca-bundle.crt"; break; fi
done
# Runtime data, schemas and loaders used by GTK. Only package library resources, not user data.
for path in share/glib-2.0/schemas share/icons share/gtk-4.0 lib/gdk-pixbuf-2.0 lib/gio/modules share/licenses; do
    if [[ -d $prefix/$path ]]; then mkdir -p "$out/$(dirname "$path")"; cp -r "$prefix/$path" "$out/$path"; fi
done
if [[ -f $prefix/bin/gdk-pixbuf-query-loaders.exe ]]; then cp "$prefix/bin/gdk-pixbuf-query-loaders.exe" "$out/"; fi
# Resolve transitive PE imports from the matching UCRT64 bin directory. Windows system imports remain OS-provided.
declare -A seen=()
mapfile -d '' queue < <(find "$out" -type f \( -iname '*.dll' -o -iname '*.exe' \) -print0)
for ((i=0;i<${#queue[@]};i++)); do
    f=${queue[i]}
    imports=$(objdump -p "$f" | awk '/DLL Name:/ {gsub(/\r/,"",$3); print $3}')
    while IFS= read -r dep; do
        [[ -n $dep ]] || continue
        k=${dep,,}; [[ ! ${seen[$k]+yes} ]] || continue; seen[$k]=1
        if [[ -f $prefix/bin/$dep ]]; then cp "$prefix/bin/$dep" "$out/$dep"; queue+=("$out/$dep"); fi
    done <<< "$imports"
done
# The loader cache produced on the build machine may contain absolute paths; generate a local one at launch.
find "$out/lib" -name loaders.cache -delete 2>/dev/null || true
cp README.md "$out/README.txt"
cat > "$out/Launch.cmd" <<'CMD'
@echo off
setlocal
cd /d "%~dp0"
set "PATH=%~dp0;%SystemRoot%\System32;%SystemRoot%"
set "GTK_DATA_PREFIX=%~dp0"
if exist "%~dp0ca-bundle.crt" set "SVX_CA_BUNDLE=%~dp0ca-bundle.crt"
set "GSETTINGS_SCHEMA_DIR=%~dp0share\glib-2.0\schemas"
set "XDG_DATA_DIRS=%~dp0share"
set "GIO_MODULE_DIR=%~dp0lib\gio\modules"
for /d %%D in ("%~dp0lib\gdk-pixbuf-2.0\*") do (
  if exist "%%~fD\loaders" set "GDK_PIXBUF_MODULEDIR=%%~fD\loaders"
)
if defined GDK_PIXBUF_MODULEDIR if exist "%~dp0gdk-pixbuf-query-loaders.exe" (
  set "GDK_PIXBUF_MODULE_FILE=%~dp0loaders.cache"
  "%~dp0gdk-pixbuf-query-loaders.exe" > "%~dp0loaders.cache"
)
SecureVaultX.exe
if errorlevel 1 pause
CMD
# Normalize batch line endings for Windows.
sed -i 's/$/\r/' "$out/Launch.cmd"
cat > "$out/InstalledLaunch.cmd" <<'CMD'
@echo off
setlocal
set "SVX_DATA_DIR=%LOCALAPPDATA%\SecureVault-X\Vaults"
if not exist "%SVX_DATA_DIR%" mkdir "%SVX_DATA_DIR%"
if not exist "%SVX_DATA_DIR%" (
  echo Cannot create the vault data directory.
  pause
  exit /b 1
)
call "%~dp0Launch.cmd"
CMD
sed -i 's/$/\r/' "$out/InstalledLaunch.cmd"
printf '\nPortable folder created: %s\nLaunch.cmd starts the GUI. Test on a clean Windows x64 system before distribution.\n' "$out"
