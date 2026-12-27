#!/bin/sh
# Everything that must hold before a commit. Needs Blood, and for the window what README.md lists.
set -eu
cd "$(dirname "$0")/.."
tools/vendor-ui.sh
mkdir -p build
blood check

# One after the other: Blood's store fails now and then when several builds write to it.
blood test core cli app tui
blood lint > build/lint.txt 2>&1
# Findings in dependencies are not ours.
if grep -E '^(core|cli|app|tui)/' build/lint.txt; then exit 1; fi
blood build agentblood.cli.main --dev -o build/agentblood-cli
blood build agentblood.main --dev -o build/agentblood
blood build agentblood.tui.main --dev -o build/agentblood-tui

for scene in welcome chat question long; do
    ./build/agentblood --demo "$scene" --shot "build/$scene.png"
    ./build/agentblood-tui --demo "$scene" --print 120x40 > "build/$scene.txt"
done
echo "Look at build/*.png and build/*.txt."
