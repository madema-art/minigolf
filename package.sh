#!/bin/sh
set -eu
mkdir -p build/Notices
cp docs/Godot.txt docs/Notices.txt art/righteous.txt art/quicksand.txt build/Notices/
cp docs/START.txt build/
cd build
zip -q OrbitClub-Windows-x64.zip OrbitClub.exe START.txt Notices/*.txt
tar czf OrbitClub-Linux-x64.tar.gz OrbitClub START.txt Notices
unzip -tq OrbitClub-Windows-x64.zip
tar tzf OrbitClub-Linux-x64.tar.gz
sha256sum OrbitClub-Windows-x64.zip OrbitClub-Linux-x64.tar.gz >SHA256SUMS
