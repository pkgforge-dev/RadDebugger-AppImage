#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm git clang lld llvm freetype2 \
	libx11 libxext libxfixes libxrandr libgl libegl

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here
echo "Building RAD Debugger from upstream source..."
echo "---------------------------------------------------------------"
BUILD_DIR=$(mktemp -d)
git clone --depth=1 https://github.com/EpicGames/raddebugger.git "$BUILD_DIR"
cd "$BUILD_DIR"

# Build the release targets, these are the names upstream's build.sh uses:
# raddbg (GUI), radbin (binary/RDI inspector) and radlink (linker)
./build.sh clang release raddbg radbin radlink

# Install to /usr, the binaries are then handed over to quick-sharun
# The logo goes to the hicolor icon directory so it is the single
# source of truth for ICON
install -Dm0755 build/raddbg /usr/bin/raddbg
install -Dm0755 build/radbin /usr/bin/radbin
install -Dm0755 build/radlink /usr/bin/radlink
install -Dm0644 data/logo.png \
	/usr/share/icons/hicolor/256x256/apps/raddbg.png

mkdir -p /usr/share/applications
cat << 'EOF' > /usr/share/applications/raddbg.desktop
[Desktop Entry]
Name=RAD Debugger
Comment=Native user-mode graphical debugger
Exec=raddbg
Icon=raddbg
Type=Application
Terminal=false
Categories=Development;Debugger;
EOF

# Output version for make-appimage.sh
git describe --tags --always | sed 's/^v//' > ~/version

cd - >/dev/null
rm -rf "$BUILD_DIR"

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi

# Note that when building manually, you want to output the version of the
# application to a ~/version file and remove VERSION from make-appimage.sh
