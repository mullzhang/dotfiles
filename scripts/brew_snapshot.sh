#!/usr/bin/env bash
set -e

mode=${1:-}
case "$mode" in
  dump|cleanup) ;;
  *) echo "Usage: $0 dump|cleanup" >&2; exit 2 ;;
esac

directory=$(cd "$(dirname "$0")/../homebrew" && pwd)
excluded=()
while IFS= read -r name || [[ -n $name ]]; do
  [[ -n $name ]] || continue
  if [[ ! $name =~ ^[a-z0-9][a-z0-9@+._/-]*$ ]]; then
    echo "Invalid cask name in excluded-casks.txt: $name" >&2
    exit 1
  fi
  excluded+=("$name")
done < "$directory/excluded-casks.txt"

workdir=$(mktemp -d "$directory/.snapshot.XXXXXX")
trap 'rm -rf "$workdir"' EXIT
file="$workdir/Brewfile"
if [[ $mode == dump ]]; then
  brew bundle dump --formula --cask --file "$file"
  if (( ${#excluded[@]} )); then
    brew bundle remove --cask --file "$file" "${excluded[@]}"
  fi
  mv "$file" "$directory/Brewfile"
else
  cp "$directory/Brewfile" "$file"
  for name in "${excluded[@]}"; do
    printf '\ncask "%s"\n' "$name" >> "$file"
  done
  brew bundle cleanup --formula --cask --file "$file" --force
fi
