#!/bin/sh
# Generate ast-grep's shell completions into a package root.
#
# Usage: gen-completions.sh <ast-grep-binary> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions. Upstream's completions come from
# clap and only register "ast-grep"; the "sg" alias is not shipped here.
set -eu

BIN=$1
ROOT=$2

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

# Write to files, never to a pipe that may close early: clap panics on EPIPE.
"$BIN" completions bash > "$BASH_DIR/ast-grep"
"$BIN" completions zsh > "$ZSH_DIR/_ast-grep"
"$BIN" completions fish > "$FISH_DIR/ast-grep.fish"

# Fail loudly if the output format changes or a shell goes missing.
grep -q 'complete .* ast-grep$' "$BASH_DIR/ast-grep"
grep -q '^#compdef ast-grep$' "$ZSH_DIR/_ast-grep"
grep -q '^complete -c ast-grep ' "$FISH_DIR/ast-grep.fish"

chmod 644 "$BASH_DIR/ast-grep" "$ZSH_DIR/_ast-grep" "$FISH_DIR/ast-grep.fish"
