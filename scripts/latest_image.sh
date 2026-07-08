#!/usr/bin/env bash
# Print the most recently modified image file in the codex-image output directory.
# Used by the codex-image skill to support "edit the last image" requests.
# Usage: latest_image.sh [directory]
# Exit 0 with the path on stdout; exit 1 if no image found.

set -euo pipefail

DIR="${1:-$HOME/ZCodeProject/generated-images}"

if [ ! -d "$DIR" ]; then
  exit 1
fi

# Newest image by modification time. Matches common bitmap extensions.
IMAGE=$(find "$DIR" -maxdepth 1 -type f \
  \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
  -exec stat -f '%m %N' {} + 2>/dev/null \
  | sort -rn | head -1 | cut -d' ' -f2-)

if [ -z "${IMAGE:-}" ]; then
  exit 1
fi

printf '%s\n' "$IMAGE"
