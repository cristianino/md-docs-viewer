#!/usr/bin/env bash
# Builds the mdocs binary for one platform.
#
#   scripts/build.sh <version> <goos> <goarch> <output-file>
#   scripts/build.sh v1.2.0 linux amd64 build/mdocs
#   scripts/build.sh v1.2.0 windows arm64 build/mdocs.exe
#
# Windows builds embed a version resource (product name, version, copyright)
# made with go-winres. Code signing (SignPath) checks those fields, and
# Windows shows them in the file properties.
set -euo pipefail

VERSION="${1:?version required, e.g. v1.2.0}"
TARGET_OS="${2:?goos required (linux, windows, darwin)}"
TARGET_ARCH="${3:?goarch required (amd64, arm64)}"
OUTFILE="${4:?output file required}"

ver="${VERSION#v}"
root="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$(dirname "$OUTFILE")"
OUTFILE="$(cd "$(dirname "$OUTFILE")" && pwd)/$(basename "$OUTFILE")"
cd "$root"

if [ "$TARGET_OS" = "windows" ]; then
  syso="rsrc_windows_${TARGET_ARCH}.syso"
  trap 'rm -f "$root/$syso"' EXIT
  # go-winres runs on the host: GOOS/GOARCH are only set for go build below.
  env -u GOOS -u GOARCH go run github.com/tc-hib/go-winres@v0.3.3 simply \
    --arch "$TARGET_ARCH" --out rsrc --manifest cli \
    --product-name mdocs \
    --file-description "mdocs - Markdown documentation viewer and exporter" \
    --product-version "$ver" --file-version "$ver" \
    --copyright "Copyright (c) 2026 Laratec SAS (MIT License)" \
    --original-filename mdocs.exe
fi

echo "→ building ${TARGET_OS}/${TARGET_ARCH} (${VERSION})"
CGO_ENABLED=0 GOOS="$TARGET_OS" GOARCH="$TARGET_ARCH" go build -trimpath \
  -ldflags "-s -w -X github.com/cristianino/mdocs/cmd/mdocs.Version=${ver}" \
  -o "$OUTFILE" .
