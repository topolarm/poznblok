#!/bin/bash
set -e

echo "Kompiluji PoznBlok..."
swiftc -o PoznBlok PoznBlok.swift -framework Cocoa

echo "Kopíruji do app bundle..."
mkdir -p PoznBlok.app/Contents/MacOS
mkdir -p PoznBlok.app/Contents/Resources
cp PoznBlok PoznBlok.app/Contents/MacOS/PoznBlok

echo "Hotovo! Spusť: open PoznBlok.app"
