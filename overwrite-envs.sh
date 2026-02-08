#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE_DIR="${1:-$SCRIPT_DIR/source}"

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Source directory not found: $SOURCE_DIR" >&2
  echo "Usage: $0 [source-directory]" >&2
  exit 1
fi

SOURCE_ENV_FILES=()
while IFS= read -r file; do
  SOURCE_ENV_FILES+=("$file")
done < <(find "$SOURCE_DIR" -maxdepth 1 -type f -name ".env*" | sort)
if [[ ${#SOURCE_ENV_FILES[@]} -eq 0 ]]; then
  echo "No .env files found in: $SOURCE_DIR" >&2
  exit 1
fi

copied_count=0
project_count=0

for project_dir in "$ROOT_DIR"/*; do
  [[ -d "$project_dir" ]] || continue

  project_name="$(basename "$project_dir")"
  if [[ "$project_name" == "$(basename "$SCRIPT_DIR")" ]] || [[ "$project_name" == "source" ]]; then
    continue
  fi

  ((project_count += 1))
  echo "Updating $project_name..."

  for source_file in "${SOURCE_ENV_FILES[@]}"; do
    file_name="$(basename "$source_file")"
    dest_name="${file_name%.source}"
    dest_file="$project_dir/$dest_name"

    cp "$source_file" "$dest_file"
    ((copied_count += 1))
    echo "  copied $file_name -> $project_name/$dest_name"
  done
done

if [[ $project_count -eq 0 ]]; then
  echo "No project directories found in: $ROOT_DIR" >&2
  exit 1
fi

echo "Done. Copied $copied_count files across $project_count projects."
