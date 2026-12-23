#!/bin/sh
# Fetches Blood's `ui` into pkg/, at the version in workspace.blood.
#
# As a normal dependency it does not build on Linux: fetched packages may not use inline assembly,
# and `ui` does (https://github.com/anomalyco/blood/issues/229). Members of the workspace may.
# Once that is fixed, `ui` and `ui.app` can be `.Blood` again and this script can go. The folder is
# called pkg/ since the manifests in it name their files that way.
set -eu
cd "$(dirname "$0")/.."
tag="v$(sed -n 's/.*toolchain: "\(.*\)".*/\1/p' workspace.blood)"
if [ "$(cat pkg/VERSION 2>/dev/null || true)" = "$tag" ]; then exit 0; fi
rm -rf pkg
git -c advice.detachedHead=false clone -q --depth 1 --branch "$tag" --filter=blob:none --sparse \
    https://github.com/anomalyco/blood pkg/blood
git -C pkg/blood sparse-checkout set --no-cone /LICENSE /pkg/ui/ /pkg/abi/ '!*_tests.blood' \
    '!/pkg/abi/export_tests/' '!/pkg/ui/examples/' '!/pkg/ui/inbox/' '!/pkg/ui/terminal/' \
    '!/pkg/ui/android/' '!/pkg/ui/web/' '!/pkg/ui/desktop/'
mv pkg/blood/pkg/ui pkg/blood/pkg/abi pkg/blood/LICENSE pkg/
rm -rf pkg/blood
# Its tests are left out, so its manifests must not name them, nor what only they need.
find pkg -name package.blood -exec sed -i \
    -e '/^ *test_deps: \[.*\],\{0,1\}$/d' -e '/^ *Batch { .*include: \[[^]]*_tests\.blood"\].*},\{0,1\}$/d' {} +
echo "$tag" > pkg/VERSION
