#!/bin/bash
# Build .deb package for Big Alloy Merge
set -e

APP="big-alloy-merge"
VERSION=$(python3 -c "from version import VERSION; print(VERSION.lstrip('v'))")
ARCH="all"
DEB_DIR="linux-dist"
DEB_OUTPUT="../${APP}_${VERSION}_${ARCH}.deb"

echo "==> Building $APP v$VERSION .deb ($ARCH)"

# Ensure directories exist
mkdir -p "$DEB_DIR/DEBIAN"
mkdir -p "$DEB_DIR/usr/share/$APP"
mkdir -p "$DEB_DIR/usr/share/applications"
mkdir -p "$DEB_DIR/usr/share/icons/hicolor/256x256/apps"
mkdir -p "$DEB_DIR/usr/share/icons/hicolor/48x48/apps"

# --- Copy all application files ---
echo "--> Copying application files..."

# Python source
for pyfile in *.py; do
    if [ "$pyfile" != "setup.py" ]; then
        cp "$pyfile" "$DEB_DIR/usr/share/$APP/"
    fi
done

# Assets
cp -r assets "$DEB_DIR/usr/share/$APP/"
cp -r music "$DEB_DIR/usr/share/$APP/"
if [ -d pictures ]; then
    cp -r pictures "$DEB_DIR/usr/share/$APP/"
fi

# Data files
for datafile in elements.txt Messages.txt theme.ico icon.png; do
    if [ -f "$datafile" ]; then
        cp "$datafile" "$DEB_DIR/usr/share/$APP/"
    fi
done

# --- .desktop file ---
cp "$DEB_DIR/usr/share/applications/big-alloy-merge.desktop" \
   "$DEB_DIR/usr/share/applications/$APP.desktop"

# --- Icons ---
# Use icon.png (convert from PNG to multiple sizes if ImageMagick is available)
if command -v convert &>/dev/null; then
    convert icon.png -resize 256x256 "$DEB_DIR/usr/share/icons/hicolor/256x256/apps/$APP.png"
    convert icon.png -resize 48x48 "$DEB_DIR/usr/share/icons/hicolor/48x48/apps/$APP.png"
else
    cp icon.png "$DEB_DIR/usr/share/icons/hicolor/256x256/apps/$APP.png"
    cp icon.png "$DEB_DIR/usr/share/icons/hicolor/48x48/apps/$APP.png"
fi

# --- Wrapper script ---
mkdir -p "$DEB_DIR/usr/bin"
cat > "$DEB_DIR/usr/bin/$APP" << 'WRAPPER'
#!/bin/sh
exec python3 /usr/share/big-alloy-merge/main.py "$@"
WRAPPER
chmod 755 "$DEB_DIR/usr/bin/$APP"

# --- Fix permissions ---
find "$DEB_DIR" -type f -exec chmod 644 {} \;
find "$DEB_DIR" -type d -exec chmod 755 {} \;
chmod 755 "$DEB_DIR/usr/bin/$APP"
chmod 755 "$DEB_DIR/DEBIAN/postinst" 2>/dev/null || true
chmod 755 "$DEB_DIR/DEBIAN/prerm" 2>/dev/null || true

# --- Build .deb ---
echo "--> Building .deb package..."
cd "$DEB_DIR"
dpkg-deb --build . "$DEB_OUTPUT"
cd ..

echo "==> Done! .deb package created at: $DEB_OUTPUT"
echo "    Install with: sudo dpkg -i $DEB_OUTPUT"
echo "    Then run: big-alloy-merge"
