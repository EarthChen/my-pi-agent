#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" XDG_CONFIG_HOME="$work/xdg root"
unset BILI_CONFIG_FILE
mkdir -p "$work/scripts"
cp -R config "$work/"
cp scripts/setup-config.sh "$work/scripts/"
cd "$work"
run() { ./scripts/setup-config.sh "$@"; }
reject() { if run "$@"; then echo "Unexpected success: $*" >&2; exit 1; fi; }
file=pi-cc-todo/config.json
todo="$XDG_CONFIG_HOME/$file"
bili="$XDG_CONFIG_HOME/billion-context/billion-context.json"
mkdir -p "$(dirname "$todo")"
echo '{}' > "$todo"
reject --install
[[ ! -e $bili && ! -L $todo ]]
cp "config/$file" "$todo"
run --install
run --install
run --check
[[ -L $todo && -L $bili ]]
backup=("$todo".bak.*)
[[ ${#backup[@]} == 1 && ! -L ${backup[0]} ]]
cmp "${backup[0]}" "$todo"
# Simulate a plugin replacing a link with an atomic save.
echo '{"changed":true}' > saved
mv saved "$bili"
reject --check
reject --install
grep -q changed "$bili"
cp config/billion-context/billion-context.json "$bili"
run --install
run --unlink
run --unlink
[[ ! -L $todo && ! -L $bili ]]
cmp "$todo" "config/$file"
rm "$todo"
ln -s missing "$todo"
reject --install
reject --unlink
[[ $(readlink "$todo") == missing ]]
rm "$todo"
echo '{' > "config/$file"
reject --install
[[ ! -L $bili && ! -e $todo ]]
echo 'PASS'
