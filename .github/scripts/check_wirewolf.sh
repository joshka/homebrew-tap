#!/usr/bin/env bash
# Starts the `Bump package` workflow when wirewolf has a newer release than the tap.
#
# The formula and the cask are checked separately, and each waits until all its files are on the
# release: the Mac archives and the app's disk image can be uploaded hours after the rest.
#
# With --dry-run, says what it would start.
set -euo pipefail
cd "$(dirname "$0")/../.."

tap="${GITHUB_REPOSITORY:-joshka/homebrew-tap}"
# The latest release that is neither a draft nor a pre-release.
release="$(gh api repos/joshka/wirewolf/releases/latest)"
version="$(jq -r '.tag_name | ltrimstr("v")' <<<"$release")"

check() {
  local package="$1" current="$2"
  shift 2

  if [ -z "$current" ]; then
    echo "::error::Can't read the current version of $package."
    return 1
  fi
  if [ "$(printf '%s\n' "$current" "$version" | sort -V | tail -n1)" = "$current" ]; then
    echo "$package $current is up to date (latest release: $version)."
    return
  fi
  local file
  for file in "$@"; do
    if ! jq -e --arg file "$file" \
      'any(.assets[]; .name == $file and .state == "uploaded")' <<<"$release" >/dev/null; then
      echo "$package $version is waiting for $file."
      return
    fi
  done
  local open
  open="$(gh pr list --repo "$tap" --head "automation/bump-$package-$version" --json url --jq '.[].url')"
  if [ -n "$open" ]; then
    echo "$package $version already has a pull request: $open"
    return
  fi
  echo "Updating $package from $current to $version."
  if [ "${dry_run:-}" != 1 ]; then
    gh workflow run bump-package.yml --repo "$tap" --field package="$package" --field version="$version"
  fi
}

if [ "${1:-}" = --dry-run ]; then
  dry_run=1
fi

check wirewolf \
  "$(sed -nE 's|.*/download/v([0-9.]+)/.*|\1|p' Formula/wirewolf.rb | head -n1)" \
  "wirewolf-v$version-"{aarch64,x86_64}-{apple-darwin,unknown-linux-gnu}.tar.gz

check wirewolf-app \
  "$(sed -nE 's/^  version "([^"]+)"/\1/p' Casks/wirewolf-app.rb)" \
  "Wirewolf_${version}_universal.dmg"
