#!/usr/bin/env bash
# Runs the tests against another version of the source: copies the checkout, uncommitted work
# included, to a scratch folder, applies a patch there and runs the suites. The checkout itself
# never changes. A last line of `tests: pass` or `tests: fail` gives the verdict, and so does the
# exit status: 0 the tests pass, 1 they fail, 2 the patch does not apply.
#   scripts/try-patch.sh PATCH [game|levels|all]
set -euo pipefail

if [[ $# -lt 1 || ! -f $1 || ! ${2:-all} =~ ^(game|levels|all)$ ]]; then
  echo 'usage: scripts/try-patch.sh PATCH [game|levels|all]' >&2
  exit 2
fi
patch=$(realpath -- "$1")
suite=${2:-all}
cd "$(dirname "$0")/.."

# One folder per patch, so different patches run side by side. The path is the same on every run, as
# godot-cli keeps a state folder for each checkout path it has seen
scratch=$PWD/.tmp/try-patch/$(basename -- "$patch")
trap 'rm -rf -- "$scratch"' EXIT
rm -rf -- "$scratch"
mkdir -p "$scratch"
# Tracked and new files, but none git ignores; a file deleted and not yet committed is passed over
git ls-files -z --cached --others --exclude-standard |
  while IFS= read -r -d '' file; do [[ ! -e $file ]] || printf '%s\0' "$file"; done |
  tar --create --null --files-from=- | tar --extract --directory "$scratch"
cp -R .godot "$scratch/.godot"
ln -s "$PWD/node_modules" "$scratch/node_modules"
cd "$scratch"
git init --quiet
git add --all
if ! git apply -- "$patch"; then
  echo 'tests: not run, the patch does not apply' >&2
  exit 2
fi

verdict=pass
if [[ $suite != levels ]]; then
  # A patch may add or move a class, which the copied class cache lacks
  node_modules/.bin/godot-cli import >/dev/null && node_modules/.bin/godot-cli test || verdict=fail
fi
if [[ $suite != game ]]; then
  bun run test:levels || verdict=fail
fi
echo "tests: $verdict"
[[ $verdict == pass ]]
