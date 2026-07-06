#!/bin/bash
# Build AppImage for Big Alloy Merge
# Requires: python3, pip, PyInstaller, appimagetool (AppImageKit)

set -e

APP="Big_Alloy_Merge"
VERSION=$(python3 -c "from version import VERSION; print(VERSION.lstrip('v'))")
ARCH="x86_64"

echo "==> Building $APP v$VERSION AppImage ($ARCH)"

# --- Step 1: PyInstaller bundle ---
echo "--> Step 1: PyInstaller bundle"
pip install pyinstaller --quiet

PYINST_CMD="pyinstaller --onedir --windowed --name '$APP' \
  --add-data 'assets:assets' \
  --add-data 'music:music' \
  --add-data 'pictures:pictures' \
  --add-data 'elements.txt:.' \
  --add-data 'Messages.txt:.' \
  --add-data 'theme.ico:.' \
  --add-data 'icon.png:.' \
  main.py"

eval "$PYINST_CMD"

# --- Step 2: Create AppDir ---
echo "--> Step 2: Create AppDir"
APPDIR="dist/$APP.AppDir"
rm -rf "$APPDIR"
mkdir -p "$APPDIR"

# Copy PyInstaller output
cp -r "dist/$APP"/* "$APPDIR/"
cp "$APP" "$APPDIR/AppRun" 2>/dev/null || true

# Create AppRun wrapper (use the bundled Python)
cat > "$APPDIR/AppRun" << 'APPRUN'
#!/bin/bash
HERE="$(dirname "$(readlink -f "$0")")"
export PATH="$HERE:$PATH"
export LD_LIBRARY_PATH="$HERE:$LD_LIBRARY_PATH"
exec "$HERE/$APP" "$@"
APPRUN
# Fix: $APP should be expanded in the heredoc
cat > "$APPDIR/AppRun" << APPRUN
#!/bin/bash
HERE="\$(dirname "\$(readlink -f "\$0")")"
export PATH="\$HERE:\$PATH"
export LD_LIBRARY_PATH="\$HERE:\$LD_LIBRARY_PATH"
exec "\$HERE/$APP" "\$@"
APPRUN
chmod +x "$APPDIR/AppRun"

# Copy icons
cp icon.png "$APPDIR/"
cp icon.png "$APPDIR/.DirIcon"
mkdir -p "$APPDIR/usr/share/icons/hicolor/256x256/apps/"
cp icon.png "$APPDIR/usr/share/icons/hicolor/256x256/apps/$APP.png"

# Create .desktop file
cat > "$APPDIR/$APP.desktop" << DESKTOP
[Desktop Entry]
Name=Big Alloy Merge
Name[zh]=合成大YK
Comment=Suika-style physics merge game
Comment[zh]=Suika 风格的物理合成小游戏
Exec=$APP
Icon=$APP
Terminal=false
Type=Application
Categories=Game;Simulation;
StartupNotify=true
X-AppImage-Version=$VERSION
DESKTOP

# --- Step 3: Build AppImage ---
echo "--> Step 3: Build AppImage with appimagetool"
if ! command -v appimagetool &>/dev/null; then
    echo "Downloading appimagetool..."
    wget -q "https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-$ARCH.AppImage" -O /tmp/appimagetool
    chmod +x /tmp/appimagetool
    APPIMAGETOOL=/tmp/appimagetool
else
    APPIMAGETOOL=$(command -v appimagetool)
fi

# Set VERSION so appimagetool embeds it in the filename
export VERSION
APPIMAGEOUT="$HOME/$APP-$VERSION-$ARCH.AppImage"
$APPIMAGETOOL "$APPDIR" "$APPIMAGEOUT"

echo "==> Done! AppImage created at: $APPIMAGEOUT"
echo "    Size: $(du -h "$APPIMAGEOUT" | cut -f1)"
