#!/usr/bin/env bash
set -euo pipefail

workspace="$(cd -- "$(dirname -- "$0")/.." && pwd)"
persistent_data="$workspace/persistent-data"

persist_directory() {
  local home_path="$1"
  local persistent_path="$persistent_data/$2"
  local source="$HOME/$home_path"
  local source_parent

  mkdir -p "$persistent_path"
  source_parent="$(dirname -- "$source")"
  mkdir -p "$source_parent"

  if [ -L "$source" ]; then
    if [ "$(readlink -f -- "$source")" = "$(readlink -f -- "$persistent_path")" ]; then
      return
    fi
    printf 'Refusing to replace unexpected symlink: %s\n' "$source" >&2
    return 1
  fi

  if [ -e "$source" ]; then
    if [ ! -d "$source" ]; then
      printf 'Expected a directory at: %s\n' "$source" >&2
      return 1
    fi
    cp -a --update=none "$source/." "$persistent_path/"
    rm -rf -- "$source"
  fi

  ln -s "$persistent_path" "$source"
}

mkdir -p "$persistent_data/xdg-data" "$persistent_data/saves"
persist_directory ".config/mozilla" "firefox-config"
persist_directory ".mozilla" "firefox-profile"
persist_directory "Desktop" "desktop"

firefox_launcher="$persistent_data/desktop/firefox.desktop"
if [ ! -e "$firefox_launcher" ]; then
  if [ ! -r /usr/share/applications/firefox.desktop ]; then
    printf 'Firefox desktop entry not found at /usr/share/applications/firefox.desktop\n' >&2
    exit 1
  fi
  cp /usr/share/applications/firefox.desktop "$firefox_launcher"
fi
chmod +x "$firefox_launcher"
