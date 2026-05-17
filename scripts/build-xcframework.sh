#!/usr/bin/env bash
# Build a SensorBioBTSDK.xcframework from a checkout of the
# mobile_bluetooth_sdk_ios source repo and produce a release-ready
# zip + SHA-256 checksum.
#
# Usage:
#   scripts/build-xcframework.sh \
#       --source-repo /path/to/mobile_bluetooth_sdk_ios \
#       --tag v7.0.109 \
#       [--output build/]
#
# The --tag arg is checked out in a temporary git worktree off the
# source repo, so the caller's working tree on the source repo is not
# disturbed. iOS device + Simulator slices only; no macOS, no x86_64
# simulator. Apple tooling only — pure `xcodebuild archive` +
# `xcodebuild -create-xcframework`, no external build wrappers.

set -euo pipefail

SOURCE_REPO=""
TAG=""
OUTPUT_DIR="build"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --source-repo) SOURCE_REPO="$2"; shift 2 ;;
        --tag)         TAG="$2"; shift 2 ;;
        --output)      OUTPUT_DIR="$2"; shift 2 ;;
        -h|--help)
            grep '^#' "$0" | sed -E 's/^# ?//'; exit 0 ;;
        *) echo "Unknown arg: $1" >&2; exit 1 ;;
    esac
done

[[ -n "$SOURCE_REPO" ]] || { echo "error: --source-repo is required" >&2; exit 1; }
[[ -n "$TAG"         ]] || { echo "error: --tag is required" >&2; exit 1; }
[[ -d "$SOURCE_REPO" ]] || { echo "error: source repo not found at $SOURCE_REPO" >&2; exit 1; }

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_DIR="$REPO_ROOT/$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"

WORKTREE="$(mktemp -d -t btsdk-build)"
trap 'git -C "$SOURCE_REPO" worktree remove --force "$WORKTREE" 2>/dev/null || true; rm -rf "$WORKTREE"' EXIT

echo "==> Checking out $TAG in temporary worktree $WORKTREE"
git -C "$SOURCE_REPO" worktree add --detach "$WORKTREE" "$TAG"

ARCHIVE_FLAGS=(
    SKIP_INSTALL=NO
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES
    -skipPackagePluginValidation
)

echo "==> Archiving iOS device slice"
xcodebuild archive \
    -scheme SensorBioBTSDK \
    -destination "generic/platform=iOS" \
    -archivePath "$OUTPUT_DIR/iphoneos.xcarchive" \
    -derivedDataPath "$OUTPUT_DIR/dd" \
    "${ARCHIVE_FLAGS[@]}" \
    -workspace "$WORKTREE" > "$OUTPUT_DIR/iphoneos-archive.log" 2>&1 || {
        echo "iOS archive failed; see $OUTPUT_DIR/iphoneos-archive.log" >&2
        tail -20 "$OUTPUT_DIR/iphoneos-archive.log" >&2
        exit 1
    }

echo "==> Archiving iOS Simulator slice"
xcodebuild archive \
    -scheme SensorBioBTSDK \
    -destination "generic/platform=iOS Simulator" \
    -archivePath "$OUTPUT_DIR/iphonesimulator.xcarchive" \
    -derivedDataPath "$OUTPUT_DIR/dd" \
    "${ARCHIVE_FLAGS[@]}" \
    -workspace "$WORKTREE" > "$OUTPUT_DIR/iphonesimulator-archive.log" 2>&1 || {
        echo "Simulator archive failed; see $OUTPUT_DIR/iphonesimulator-archive.log" >&2
        tail -20 "$OUTPUT_DIR/iphonesimulator-archive.log" >&2
        exit 1
    }

echo "==> Combining into SensorBioBTSDK.xcframework"
rm -rf "$OUTPUT_DIR/SensorBioBTSDK.xcframework"
xcodebuild -create-xcframework \
    -framework "$OUTPUT_DIR/iphoneos.xcarchive/Products/Library/Frameworks/SensorBioBTSDK.framework" \
    -framework "$OUTPUT_DIR/iphonesimulator.xcarchive/Products/Library/Frameworks/SensorBioBTSDK.framework" \
    -output "$OUTPUT_DIR/SensorBioBTSDK.xcframework"

echo "==> Zipping"
( cd "$OUTPUT_DIR" && rm -f SensorBioBTSDK.xcframework.zip && \
  ditto -c -k --keepParent --sequesterRsrc SensorBioBTSDK.xcframework SensorBioBTSDK.xcframework.zip )

CHECKSUM="$(swift package compute-checksum "$OUTPUT_DIR/SensorBioBTSDK.xcframework.zip")"

echo
echo "==> Done."
echo "    artifact:  $OUTPUT_DIR/SensorBioBTSDK.xcframework.zip"
echo "    checksum:  $CHECKSUM"
echo
echo "Update Package.swift with:"
echo "    url: \"https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios_binary/releases/download/$TAG/SensorBioBTSDK.xcframework.zip\""
echo "    checksum: \"$CHECKSUM\""
