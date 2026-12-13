#!/bin/sh

set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
out_dir=${1:-"$repo_root/dist"}
version=${MOONCLAW_RELEASE_VERSION:-$(sed -n 's/^version = "\([^"]*\)"/\1/p' "$repo_root/moon.mod" | head -n 1)}
release_base_url=${MOONCLAW_RELEASE_BASE_URL:-"https://github.com/vectie/moonclaw/releases/download/v$version"}
MACOSX_DEPLOYMENT_TARGET=${MACOSX_DEPLOYMENT_TARGET:-11.0}
export MACOSX_DEPLOYMENT_TARGET
system_name=$(uname -s)
machine_name=$(uname -m)

case "$system_name" in
  Darwin) platform=macos ;;
  Linux) platform=linux ;;
  *)
    echo "unsupported release platform: $system_name" >&2
    exit 1
    ;;
esac

case "$machine_name" in
  arm64|aarch64) architecture=arm64 ;;
  x86_64|amd64) architecture=x86_64 ;;
  *)
    echo "unsupported release architecture: $machine_name" >&2
    exit 1
    ;;
esac

asset_name="moonclaw-$version-$platform-$architecture.tar.gz"
stage_dir="$out_dir/.moonclaw-$version-$platform-$architecture"
archive_path="$out_dir/$asset_name"
manifest_path="$out_dir/release-manifest.json"
checksums_path="$out_dir/checksums.txt"

mkdir -p "$out_dir"
rm -rf "$stage_dir"
mkdir -p "$stage_dir"

moon -C "$repo_root" run scripts/buildinfo.mbtx
moon -C "$repo_root" run scripts/bundle.mbtx -- release "$(cd "$stage_dir" && pwd)"
if [ -n "${MOONCLAW_CODESIGN_IDENTITY:-}" ] && [ "$platform" = macos ]; then
  codesign --force --options runtime --timestamp --sign "$MOONCLAW_CODESIGN_IDENTITY" "$stage_dir/moonclaw"
fi

tar -C "$stage_dir" -czf "$archive_path" moonclaw
checksum=$(shasum -a 256 "$archive_path" | awk '{print $1}')
printf '%s  %s\n' "$checksum" "$asset_name" > "$checksums_path"

moon run "$repo_root/scripts/buildinfo.mbtx" -- manifest "$manifest_path" "$version" "$platform" "$architecture" "$asset_name" "$checksum" "$release_base_url"

rm -rf "$stage_dir"
printf '%s\n' "$archive_path" "$manifest_path" "$checksums_path"
