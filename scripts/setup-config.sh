#!/usr/bin/env bash
set -euo pipefail
umask 077
root=$(cd "$(dirname "$0")/../config" && pwd -P)
xdg=${XDG_CONFIG_HOME:-"$HOME/.config"}
files=(billion-context/billion-context.json pi-cc-todo/config.json rpiv-ask-user-question/config.json)
fail() { echo "$*" >&2; exit 1; }
case ${1:-} in
  --check|--install|--unlink) mode=$1 ;;
  *) fail "Usage: $0 --check|--install|--unlink" ;;
esac
[[ $# == 1 && $xdg == /* && -z ${BILI_CONFIG_FILE:-} ]] || fail 'Use one option, an absolute XDG path and no BILI_CONFIG_FILE override.'

# Validate every destination before modifying any file. Never adopt an unknown link.
for file in "${files[@]}"; do
  src=$root/$file
  dst=$xdg/$file
  [[ -f $src && ! -L $src && ! -L ${src%/*} ]] || fail "Expected regular source: $src"
  node -e 'try {
    const value = JSON.parse(require("node:fs").readFileSync(process.argv[1], "utf8"));
    if (!value || typeof value !== "object" || Array.isArray(value)) process.exit(1);
  } catch { process.exit(1); }' "$src" || fail "Expected JSON object: $src"
  [[ ! -L ${dst%/*} ]] || fail "Linked directory: ${dst%/*}"
  if [[ -L $dst ]]; then
    [[ $(readlink "$dst") == "$src" ]] || fail "Foreign link: $dst"
  else
    [[ $mode != --check ]] || fail "Not linked: $dst"
    if [[ -e $dst ]]; then
      [[ -f $dst && ! $src -ef $dst ]] && cmp -s "$src" "$dst" || fail "Conflict: $dst"
    fi
  fi
done

stage=''
trap 'if [[ -n $stage ]]; then rm -f "$stage/new"; rmdir "$stage"; fi' EXIT
for file in "${files[@]}"; do
  src=$root/$file
  dst=$xdg/$file
  case $mode in
    --check) echo "OK: $dst"; continue ;;
    --install) [[ ! -L $dst ]] || continue ;;
    --unlink) [[ -L $dst ]] || continue ;;
  esac
  mkdir -p "${dst%/*}"
  stage=$(mktemp -d "${dst%/*}/.pi-config.XXXXXXXX")
  if [[ $mode == --install ]]; then
    ln -s "$src" "$stage/new"
    if [[ -f $dst ]]; then
      backup=$(mktemp "$dst.bak.XXXXXXXX")
      cp "$dst" "$backup"
      cmp -s "$src" "$backup" || fail "Changed during backup: $dst"
      echo "Backup: $backup"
    fi
  else
    cp "$src" "$stage/new"
  fi
  mv -f "$stage/new" "$dst"
  rmdir "$stage"
  stage=''
  echo "$mode: $dst"
done
