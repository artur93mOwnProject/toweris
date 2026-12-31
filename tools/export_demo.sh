#!/bin/sh
# Buduje demo na Windows, macOS i Linux do build/ (poza gitem) i pakuje je do wysłania na itch.io.
# Wymaga szablonów eksportu Godota tej samej wersji co edytor (Edytor -> Zarządzaj szablonami eksportu).
# Użycie (z katalogu projektu): sh tools/export_demo.sh
set -e
cd "$(dirname "$0")/.."
version=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
mkdir -p build/windows build/macos build/linux
godot --headless --path . --import >/dev/null 2>&1
godot --headless --path . --script res://tools/write_licenses.gd -- build/LICENSES.txt
for name in Windows macOS Linux; do
	log=build/export_$name.log
	# Przy zamykaniu eksportera Godot zgłasza niezwolnione zasoby („at exit”); to nie psuje paczki.
	if ! godot --headless --path . --export-release "$name" >"$log" 2>&1 || grep "^ERROR" "$log" | grep -qv "at exit"; then
		echo "Eksport $name się nie udał:"; grep "^ERROR" "$log" | grep -v "at exit" | head -5; exit 1
	fi
done
for folder in windows macos linux; do cp build/LICENSES.txt "build/$folder/"; done
chmod +x build/linux/Toweris.x86_64
(cd build/windows && zip -qr "../toweris-demo-$version-windows.zip" Toweris.exe LICENSES.txt)
(cd build/linux && zip -qr "../toweris-demo-$version-linux.zip" Toweris.x86_64 LICENSES.txt)
cp build/macos/Toweris.zip "build/toweris-demo-$version-macos.zip"
(cd build/macos && zip -q "../toweris-demo-$version-macos.zip" LICENSES.txt)
ls -lh build/*.zip
