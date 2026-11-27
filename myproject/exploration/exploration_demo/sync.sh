#!/bin/bash
# Refresh this demo's copies of the real sources (mascot rig + biome scenes + their images) before previewing
# or publishing. Plain file copies: every source already uses the same asset paths as this project.
cd "$(dirname "$0")"; X=..
cp $X/explorer/explorer.rml .; mkdir -p assets/parts; cp $X/explorer/assets/parts/*.png assets/parts/
for b in forest mountain beach; do d=$X/${b}_exploration; [ -d $d ] || continue; cp $d/$b.rml .; mkdir -p assets/$b; cp -r $d/assets/$b/* assets/$b/; done
echo synced
