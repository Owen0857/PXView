#!/usr/bin/env bash
# PXView packaging script — run inside MinGW64 shell or via env-activate.bat
# Output: dist/PXView-<version>/  (ready-to-run portable folder)

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/build.dir"
EXE="$BUILD_DIR/PXView.exe"

if [ ! -f "$EXE" ]; then
    echo "[error] PXView.exe not found in build.dir — run build.sh first"
    exit 1
fi

# Read version from CMakeLists.txt
MAJOR=$(grep 'set(PX_VERSION_MAJOR' "$SCRIPT_DIR/CMakeLists.txt" | grep -o '[0-9]*')
MINOR=$(grep 'set(PX_VERSION_MINOR' "$SCRIPT_DIR/CMakeLists.txt" | grep -o '[0-9]*')
MICRO=$(grep 'set(PX_VERSION_MICRO' "$SCRIPT_DIR/CMakeLists.txt" | grep -o '[0-9]*')
VERSION="${MAJOR}.${MINOR}.${MICRO}"

DIST_DIR="$SCRIPT_DIR/dist/PXView-${VERSION}"

echo "[package] Version : $VERSION"
echo "[package] Output  : $DIST_DIR"

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

# --- Step 1: copy exe ---
echo "[package] Copying exe..."
cp "$EXE" "$DIST_DIR/"

# --- Step 2: copy all runtime DLLs from mingw64/bin ---
echo "[package] Copying runtime DLLs..."
MINGW_BIN=/mingw64/bin
RUNTIME_DLLS=(
    Qt5Core.dll
    Qt5Gui.dll
    Qt5Widgets.dll
    Qt5WinExtras.dll
    Qt5Svg.dll
    libpython3.14.dll
    libfftw3-3.dll
    libusb-1.0.dll
    libglib-2.0-0.dll
    libgcc_s_seh-1.dll
    libstdc++-6.dll
    libwinpthread-1.dll
    zlib1.dll
    libbz2-1.dll
    libiconv-2.dll
    libintl-8.dll
    libpcre2-8-0.dll
    libpcre2-16-0.dll
    libpng16-16.dll
    libfreetype-6.dll
    libharfbuzz-0.dll
    libgraphite2.dll
    libbrotlicommon.dll
    libbrotlidec.dll
    libicudt78.dll
    libicuin78.dll
    libicuuc78.dll
    libmd4c.dll
    libdouble-conversion.dll
    libzstd.dll
)
for dll in "${RUNTIME_DLLS[@]}"; do
    src="$MINGW_BIN/$dll"
    if [ -f "$src" ]; then
        cp "$src" "$DIST_DIR/"
    else
        echo "[warn] not found: $dll"
    fi
done

# --- Step 3: Qt plugins (manual copy — windeployqt unreliable in this env) ---
echo "[package] Copying Qt plugins..."
QT_PLUGINS=/mingw64/share/qt5/plugins
mkdir -p "$DIST_DIR/platforms" \
         "$DIST_DIR/styles" \
         "$DIST_DIR/imageformats" \
         "$DIST_DIR/iconengines" \
         "$DIST_DIR/bearer" \
         "$DIST_DIR/generic" \
         "$DIST_DIR/printsupport"
cp "$QT_PLUGINS/platforms/qwindows.dll"                    "$DIST_DIR/platforms/"
cp "$QT_PLUGINS/styles/qwindowsvistastyle.dll"             "$DIST_DIR/styles/"
cp "$QT_PLUGINS/imageformats/qsvg.dll"                     "$DIST_DIR/imageformats/"
cp "$QT_PLUGINS/imageformats/qjpeg.dll"                    "$DIST_DIR/imageformats/"
cp "$QT_PLUGINS/imageformats/qico.dll"                     "$DIST_DIR/imageformats/"
cp "$QT_PLUGINS/iconengines/qsvgicon.dll"                  "$DIST_DIR/iconengines/"
cp "$QT_PLUGINS/bearer/qgenericbearer.dll"                 "$DIST_DIR/bearer/"
cp "$QT_PLUGINS/generic/qtuiotouchplugin.dll"              "$DIST_DIR/generic/"
cp "$QT_PLUGINS/printsupport/windowsprintersupport.dll"    "$DIST_DIR/printsupport/"

# --- Step 4: Python stdlib (libsigrokdecode needs it) ---
echo "[package] Copying Python stdlib..."
PYTHON_VER=3.14
PYTHON_LIB=/mingw64/lib/python${PYTHON_VER}
DIST_PYLIB="$DIST_DIR/lib/python${PYTHON_VER}"
mkdir -p "$DIST_PYLIB"

# copy stdlib — skip large/unused dirs
cp -r "$PYTHON_LIB"/. "$DIST_PYLIB/"
rm -rf "$DIST_PYLIB/test" "$DIST_PYLIB/tests" \
       "$DIST_PYLIB/tkinter" "$DIST_PYLIB/idlelib" \
       "$DIST_PYLIB/ensurepip" "$DIST_PYLIB/turtle.py" \
       "$DIST_PYLIB/turtledemo" 2>/dev/null || true

# --- Step 5: protocol decoders ---
# Windows GetDecodeScriptDir() looks for <exe_dir>/decoders first
# Also mirror released layout: libsigrokdecode/decoders/
echo "[package] Copying decoders..."
cp -r "$SCRIPT_DIR/libsigrokdecode/decoders" "$DIST_DIR/"
mkdir -p "$DIST_DIR/libsigrokdecode"
cp -r "$SCRIPT_DIR/libsigrokdecode/decoders" "$DIST_DIR/libsigrokdecode/"

# --- Step 6: language files (Windows: GetAppDataDir()/lang = exe dir) ---
echo "[package] Copying lang..."
cp -r "$SCRIPT_DIR/lang" "$DIST_DIR/"

# --- Step 7: res and demo (Windows: GetAppDataDir()/res = exe dir) ---
echo "[package] Copying app resources..."
for d in res demo; do
    src="$SCRIPT_DIR/PXView/$d"
    [ -d "$src" ] && cp -r "$src" "$DIST_DIR/"
done

echo ""
echo "[package] Done: $DIST_DIR"
echo "[package] Contents:"
ls "$DIST_DIR"
