![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/ast-grep-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/ast-grep-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/ast-grep-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/ast-grep-debian)

<h1>
   <p align="center">
     <a href="https://ast-grep.github.io/"><img src="https://github.com/dariogriffo/ast-grep-debian/blob/main/ast-grep-logo.svg" alt="ast-grep Logo" width="220" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/ast-grep-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>ast-grep for Debian
   </p>
</h1>
<p align="center">
 ast-grep is a structural code search, lint and rewrite tool: find and change code by its syntax tree, in more than 20 languages.
</p>

# ast-grep for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [ast-grep](https://github.com/ast-grep/ast-grep/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions

Upstream publishes no i386, armel, armhf or riscv64 Linux binaries, so those
architectures are not available.

> ℹ️ The package installs the command as **`ast-grep`** only. Upstream also
> ships a short alias **`sg`**, which is left out on purpose: `/usr/bin/sg` is
> the standard "switch group" command on every Debian and Ubuntu release (from
> `login`, or `util-linux-extra` on newer releases), so shipping it would
> collide with a system package. If you want the short name, add
> `alias sg=ast-grep` to your shell profile. Bash, zsh and fish completions are
> included.

The binaries are upstream's own glibc builds, repackaged unchanged. They only
need `libc6` and `libgcc-s1`: amd64 needs glibc 2.34 and arm64 glibc 2.18, so
both run on every supported distribution.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the ast-grep source code, see
[ast-grep](https://github.com/ast-grep/ast-grep/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-ast-grep-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-ast-grep-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/ast-grep-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y ast-grep
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/ast-grep-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <ast_grep_version> <build_version> <architecture>
# Example: ./build.sh 0.51.4 1 arm64
```

### Build for all architectures
```sh
./build.sh <ast_grep_version> <build_version> all
# Example: ./build.sh 0.51.4 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64)

## Disclaimer

- This repo is not open for issues related to ast-grep. This repo is only for _unofficial_ Debian packaging.
