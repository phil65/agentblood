#!/bin/sh
# Fetches Blood's `ui` and `tui` into pkg/, at the version in workspace.blood.
#
# As a normal dependency it does not build on Linux: fetched packages may not use inline assembly,
# and `ui` does (https://github.com/anomalyco/blood/issues/229). Members of the workspace may.
# Once that is fixed, `ui` and `ui.app` can be `.Blood` again and this script can go. The folder is
# called pkg/ since the manifests in it name their files that way. `tui`, `terminal` and `vt` stand on
# parts of `ui`, and there can be only one of each, so they are members too.
set -eu
cd "$(dirname "$0")/.."
tag="v$(sed -n 's/.*toolchain: "\(.*\)".*/\1/p' workspace.blood)"
if [ "$(cat pkg/VERSION 2>/dev/null || true)" = "$tag tui vt mermaid" ]; then exit 0; fi
rm -rf pkg
git -c advice.detachedHead=false clone -q --depth 1 --branch "$tag" --filter=blob:none --sparse \
    https://github.com/anomalyco/blood pkg/blood
git -C pkg/blood sparse-checkout set --no-cone /LICENSE /pkg/ui/ /pkg/abi/ /pkg/tui/ /pkg/terminal/ /pkg/vt/ '!*_tests.blood' \
    '!/pkg/abi/export_tests/' '!/pkg/ui/examples/' '!/pkg/ui/inbox/' '!/pkg/ui/terminal/' \
    '!/pkg/ui/android/' '!/pkg/ui/web/' '!/pkg/ui/desktop/'
mv pkg/blood/pkg/ui pkg/blood/pkg/abi pkg/blood/pkg/tui pkg/blood/pkg/terminal pkg/blood/pkg/vt pkg/blood/LICENSE pkg/
rm -rf pkg/blood
# Drawing `mermaid` with characters is in no release yet (0.0.25 lacks it), so it comes from a commit. As a
# dependency from there it would bring its own `color`. Once a release has it, this can be `.Blood`.
mermaid=2e17b5ec415d6d159adc1df85a5cbd34fe018ba2
git clone -q --no-checkout --filter=blob:none https://github.com/anomalyco/blood pkg/blood
git -C pkg/blood checkout -q "$mermaid" -- pkg/mermaid
mv pkg/blood/pkg/mermaid pkg/
rm -rf pkg/blood pkg/mermaid/*_tests.blood
# Its tests are left out, so its manifests must not name them, nor what only they need.
find pkg -name package.blood -exec sed -i \
    -e '/^ *test_deps: \[.*\],\{0,1\}$/d' -e '/^ *Batch { .*include: \[[^]]*_tests\.blood"\].*},\{0,1\}$/d' {} +
# These are no members here.
find pkg -name package.blood -exec sed -i -E \
    's/Dep \{ name: "(ansi|color|fuzzy|gpu|motion|xml)" \}/Dep { name: "\1", source: .Blood }/g' {} +
echo "$tag tui vt mermaid" > pkg/VERSION
