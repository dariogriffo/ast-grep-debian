AST_GREP_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$AST_GREP_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <ast_grep_version> <build_version> [architecture]"
    echo "Example: $0 0.51.4 1 arm64"
    echo "Example: $0 0.51.4 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, all"
    exit 1
fi

# Upstream tags have no prefix (e.g. 0.51.4).
UPSTREAM_REPO="ast-grep/ast-grep"
UPSTREAM_URL="https://github.com/${UPSTREAM_REPO}/releases/download/${AST_GREP_VERSION}"

# Map a Debian architecture to upstream's asset spelling. Upstream publishes
# no i686 Linux build (only Windows), so there is no i386 package.
get_ast_grep_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "app-x86_64-unknown-linux-gnu" ;;
        "arm64") echo "app-aarch64-unknown-linux-gnu" ;;
        *)       echo "" ;;
    esac
}

# glibc floor of upstream's binaries, measured with
# readelf --dyn-syms -W ast-grep | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -1
# amd64 needs 2.34 and arm64 2.18: both run on every suite (jammy has 2.35).
get_libc_min() {
    case "$1" in
        "amd64") echo "2.34" ;;
        "arm64") echo "2.18" ;;
    esac
}

# Upstream publishes no checksums file, but GitHub records each asset's
# sha256 in the release metadata: the download must match it.
verify_digest() {
    local file=$1 sum
    sum=$(sha256sum "$file" | cut -d' ' -f1)
    if ! curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
            "https://api.github.com/repos/${UPSTREAM_REPO}/releases/tags/${AST_GREP_VERSION}" \
        | tr -d ' \n' | sed 's/"name":"/\n/g' \
        | grep -q "^${file}\".*\"digest\":\"sha256:${sum}\""; then
        echo "❌ $file does not match the sha256 digest GitHub records for it (or the API was unreachable; set GITHUB_TOKEN)"
        return 1
    fi
}

# The zip holds "ast-grep" and its "sg" alias at the top level (no
# directory). Only ast-grep is kept: /usr/bin/sg belongs to login /
# util-linux-extra on every suite.
download_release() {
    local release=$1

    rm -rf "$release" || true
    rm -f "${release}.zip" || true

    if ! wget -q "${UPSTREAM_URL}/${release}.zip"; then
        echo "❌ Failed to download ${release}.zip"
        return 1
    fi

    if ! verify_digest "${release}.zip"; then
        rm -f "${release}.zip"
        return 1
    fi

    mkdir -p "$release"
    if ! unzip -q "${release}.zip" ast-grep -d "$release"; then
        echo "❌ Failed to extract ${release}.zip"
        return 1
    fi
    rm -f "${release}.zip"

    if [ ! -f "$release/ast-grep" ]; then
        echo "❌ Unexpected zip layout for $release (missing ast-grep binary)"
        return 1
    fi
    chmod +x "$release/ast-grep"
}

# Shell completions come from running ast-grep, and they are the same for
# every architecture, so they are generated once with the binary that runs
# on this machine (the arm64 binary can't run in the amd64 build image).
generate_completions() {
    local native_arch native_release

    case "$(uname -m)" in
        x86_64)        native_arch=amd64 ;;
        aarch64|arm64) native_arch=arm64 ;;
        *) echo "❌ No ast-grep binary runs on $(uname -m) to generate completions"; return 1 ;;
    esac
    native_release=$(get_ast_grep_release "$native_arch")

    if ! download_release "$native_release"; then
        echo "❌ Failed to download ast-grep to generate completions"
        return 1
    fi

    rm -rf completions
    if ! sh debian/gen-completions.sh "$native_release/ast-grep" completions; then
        echo "❌ Failed to generate shell completions"
        return 1
    fi
    rm -rf "$native_release"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local ast_grep_release

    ast_grep_release=$(get_ast_grep_release "$build_arch")
    if [ -z "$ast_grep_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64"
        return 1
    fi

    echo "Building for architecture: $build_arch using $ast_grep_release"

    if ! download_release "$ast_grep_release"; then
        echo "❌ Failed to prepare ast-grep binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$AST_GREP_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "ast-grep-$build_arch" \
        --build-arg AST_GREP_VERSION="$AST_GREP_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg AST_GREP_RELEASE="$ast_grep_release" \
        --build-arg LIBC_MIN="$(get_libc_min "$build_arch")"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "ast-grep-$build_arch")"
    if ! docker cp "$id:/ast-grep_$FULL_VERSION.deb" - > "./ast-grep_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./ast-grep_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$ast_grep_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_completions; then
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building ast-grep $AST_GREP_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures
    ARCHITECTURES=("amd64" "arm64")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la ast-grep_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions
