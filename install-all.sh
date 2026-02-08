#!/usr/bin/env bash
set -euo pipefail

if ! command -v pnpm >/dev/null 2>&1; then
  echo "pnpm is not installed or not in PATH"
  exit 1
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
parent_dir="$(cd -- "$script_dir/.." && pwd)"

for dir in "$parent_dir"/*; do
  [ -d "$dir" ] || continue
  [ "$(basename "$dir")" = "dev" ] && continue
  [ -f "$dir/package.json" ] || continue

  echo "Installing dependencies in $(basename "$dir")"
  (cd "$dir" && pnpm i)
done
