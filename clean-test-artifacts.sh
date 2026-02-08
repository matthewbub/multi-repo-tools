#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
parent_dir="$(cd -- "$script_dir/.." && pwd)"

for dir in "$parent_dir"/*; do
  [ -d "$dir" ] || continue
  [ "$(basename "$dir")" = "dev" ] && continue
  [ -f "$dir/package.json" ] || continue

  for artifact_dir in playwright test-results; do
    target="$dir/$artifact_dir"

    if [ -d "$target" ]; then
      echo "Removing $target"
      rm -rf "$target"
    else
      echo "Skipping $target (not found)"
    fi
  done
done
