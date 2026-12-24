<div align="center">

# ast-grep

**Structural code search, lint and rewrite.**

![GitHub Release](https://img.shields.io/github/v/release/ast-grep/ast-grep?display_name=tag)
![GitHub License](https://img.shields.io/github/license/ast-grep/ast-grep)

</div>

## About

ast-grep searches code by its syntax tree instead of by text. Patterns are
written as ordinary code with metavariables, so `ast-grep -p 'console.log($A)'`
matches every such call regardless of spacing or line breaks, and `-r` rewrites
each match. `ast-grep scan` checks a project against YAML lint rules (with
fixes), `ast-grep test` tests those rules, and `ast-grep lsp` runs it as a
language server for your editor. It is built on tree-sitter and supports more
than 20 languages.

**The package installs the command as `ast-grep` only.** Upstream also ships a
short alias `sg`, which is left out on purpose: `/usr/bin/sg` is the standard
"switch group" command (from `login` or `util-linux-extra`) on every Debian and
Ubuntu release. If you want the short name, add `alias sg=ast-grep` to your
shell profile. Bash, zsh and fish completions are included.

**[Read the documentation](https://ast-grep.github.io/)**
