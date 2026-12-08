#!/usr/bin/env bash
set -e

mode=${1:-}
if [[ $mode != cleanup && ! ( $mode == dump && $# == 1 ) ]]; then
  echo "Usage: $0 dump | cleanup [brew bundle cleanup options...]" >&2
  exit 2
fi
shift

directory=$(cd "$(dirname "$0")/../homebrew" && pwd)
workdir=$(mktemp -d "$directory/.snapshot.XXXXXX")
trap 'rm -rf "$workdir"' EXIT
file="$workdir/Brewfile"
exclusions="$workdir/exclusions"
: > "$exclusions"
for kind in formulae casks; do
  directive=brew
  [[ $kind != casks ]] || directive=cask
  list="$directory/excluded-$kind.txt"
  while IFS= read -r name || [[ -n $name ]]; do
    [[ -n $name ]] || continue
    if [[ ! $name =~ ^[a-z0-9][a-z0-9@+._/-]*$ ]]; then
      echo "Invalid package name in $list: $name" >&2
      exit 1
    fi
    printf '%s "%s"\n' "$directive" "$name" >> "$exclusions"
  done < "$list"
done

if [[ $mode == dump ]]; then
  brew bundle dump --formula --cask --file "$file"
  # Homebrew writes description lines immediately before the entry they describe.
  awk -F, '
    FILENAME == ARGV[1] { excluded[$0] = 1; next }
    /^#/ { description = description $0 "\n"; next }
    {
      if (!($1 in excluded)) printf "%s%s\n", description, $0
      description = ""
    }
  ' "$exclusions" "$file" > "$workdir/shared"
  mv "$workdir/shared" "$directory/Brewfile"
else
  cp "$directory/Brewfile" "$file"
  printf '\n' >> "$file"
  cat "$exclusions" >> "$file"
  brew bundle cleanup --formula --cask --file "$file" "$@"
fi
