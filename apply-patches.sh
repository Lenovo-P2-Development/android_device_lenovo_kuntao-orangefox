#!/usr/bin/env bash
set -euo pipefail
device_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
top=$(cd "$device_dir/../../.." && pwd)
projects=(bootable/recovery build/soong)
patches=(recovery.patch soong.patch)
bases=(c830136641780dad034776e1a035b10a8b84bcc4 6dc77879464584ef3f178cae622134ed0bf19e1e)
pending=()
for i in "${!projects[@]}"; do
  p="$top/${projects[$i]}"
  patch="$device_dir/patches/${patches[$i]}"
  [[ $(git -C "$p" rev-parse HEAD) == "${bases[$i]}" ]] || {
    echo "Unexpected base revision: ${projects[$i]}" >&2; exit 1;
  }
  if git -C "$p" apply --reverse --check "$patch" >/dev/null 2>&1; then
    echo "Already applied: ${patches[$i]}"
  else
    git -C "$p" apply --check "$patch"
    pending+=("$i")
  fi
done
for i in "${pending[@]}"; do
  git -C "$top/${projects[$i]}" apply "$device_dir/patches/${patches[$i]}"
  echo "Applied: ${patches[$i]}"
done
