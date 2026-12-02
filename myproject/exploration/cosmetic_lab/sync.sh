#!/bin/bash
# Refresh this preview project's copy of the production mascot rig (explorer.rml + its part images).
# lab.rml (the CosmeticLab artboard) is this project's own file; explorer.rml here is a plain copy, never edit it.
cd "$(dirname "$0")"
cp ../explorer/explorer.rml . && mkdir -p assets/parts && cp ../explorer/assets/parts/*.png assets/parts/
echo synced
