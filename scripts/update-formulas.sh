#!/bin/bash
# SPDX-License-Identifier: MIT
# Pin every formula to the latest stable Erebine/binaries release, and the cask
# to the newest release of Erebine Desktop there.
#
# Resolves the latest release tag, downloads each asset, and rewrites each
# formula block's url and sha256 (Homebrew reads the version from the url's
# release tag) and the cask's version and sha256 (its url interpolates the
# version). Run after each release, then commit the result.
#
# Each formula carries one block per platform (on_macos/on_arm,
# on_linux/on_intel and on_linux/on_arm), and each block states its own url,
# whose release tag is its version, and sha256, because the platforms have
# not always been released together: v2.0.0 and v2.0.1 shipped Linux x86_64
# assets alone, and Linux aarch64 assets start at v2.10.0. Each block is
# therefore pinned on its own.
# A release that carries the Linux asset but not the Darwin one moves the
# Linux block and leaves the macOS block on the release it already names.
# A block for a platform no release has carried yet names the first release
# expected to carry it, with a sha256 of 64 zeros; it is pinned by the first
# run against a release that has its asset, and scripts/check-license.sh
# fails until then.
#
# Env:
#   TAG       release tag to pin the formulas to (default: latest stable release)
#   DESKTOP_TAG  release tag to pin the cask to (default: the newest
#             desktop-macos-vX.Y.Z; it is never the latest stable release)
#   GH_TOKEN  optional GitHub token for API/download requests
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
FORMULAE="$HERE/../Formula"
CASK="$HERE/../Casks/erebine-desktop.rb"
REPO="Erebine/binaries"

AUTH=()
[ -n "${GH_TOKEN:-}" ] && AUTH=(-H "Authorization: Bearer ${GH_TOKEN}")

if [ -z "${TAG:-}" ]; then
  TAG="$(curl -fsSL ${AUTH[@]+"${AUTH[@]}"} \
    "https://api.github.com/repos/${REPO}/releases/latest" \
    | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -1)"
fi
[ -n "$TAG" ] || { echo "could not resolve the latest release tag"; exit 1; }
VERSION="${TAG#v}"

# Erebine Desktop has releases of its own, desktop-macos-vX.Y.Z, on its own
# schedule. The list is newest first; the version decides all the same, since a
# fix to an older version can be published after a newer one.
if [ -z "${DESKTOP_TAG:-}" ]; then
  DESKTOP_TAG="$(curl -fsSL ${AUTH[@]+"${AUTH[@]}"} \
    "https://api.github.com/repos/${REPO}/releases?per_page=100" \
    | sed -n 's/.*"tag_name": *"\(desktop-macos-v[0-9][0-9.]*\)".*/\1/p' | sort -V | tail -1)"
fi

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Finds every block of a formula or cask whose url downloads an asset named
# by MATCH_RE, and either rewrites them (mode=pin) or reports them
# (mode=read). The macOS arm64 asset has two blocks in each formula: on_arm,
# and the on_intel block that repeats it so an Intel Mac stops on the formula's
# arm64 requirement. Both move together.
#
# The block is the run of stanzas around that url line, bounded by a `do`
# line, an `end` line, a `def`, the class line or another url. That is what
# makes it work whether the url comes before the sha256 (formulas) or after
# the version (the cask), at any indentation, and it is why the on_macos block
# is never touched when the on_linux block is pinned. Nothing here anchors on
# a fixed number of leading spaces: an expression that anchored on two spaces
# is how this script once moved every url to a new release while leaving every
# version and checksum behind, and still exited 0.
#
# A formula block states no version: Homebrew reads it from the release tag
# in the url. The cask states its version, and its url interpolates it
# (#{version}), so the url line is left as written and the version moves.
#
#   mode=pin   rewrites, in each such block, a literal url to URL, the version
#              (if the block states one) to VERSION and the sha256 to SUM,
#              and prints the whole file.
#   mode=read  prints "url|version|sha256" for each such block as Homebrew
#              resolves it -- #{version} substituted, and the version read
#              from the url's tag when the block states none -- or "" if none.
BLOCK_AWK='
  function value(s) { match(s, /"[^"]*"/); return substr(s, RSTART + 1, RLENGTH - 2) }
  function basename(u,    n, parts) { n = split(u, parts, "/"); return parts[n] }
  function tag_version(u) {
    sub(/^.*\/releases\/download\//, "", u); sub(/\/.*$/, "", u); sub(/^v/, "", u); return u
  }
  function visit(i) {
    if (line[i] ~ /^[[:space:]]*version[[:space:]]+"/) {
      if (mode == "pin") sub(/"[^"]*"/, "\"" version "\"", line[i])
      got_version = value(line[i])
    }
    if (line[i] ~ /^[[:space:]]*sha256[[:space:]]+"/) {
      if (mode == "pin") sub(/"[^"]*"/, "\"" sum "\"", line[i])
      got_sha = value(line[i])
    }
  }
  { line[NR] = $0 }
  END {
    boundary = "^[[:space:]]*(url[[:space:]]|end([[:space:]]|$)|def[[:space:]]|class[[:space:]])|[[:space:]]do[[:space:]]*$"
    n = 0
    for (i = 1; i <= NR; i++)
      if (line[i] ~ /^[[:space:]]*url[[:space:]]+"/ && basename(value(line[i])) ~ match_re) hits[++n] = i
    for (k = 1; k <= n; k++) {
      hit = hits[k]; got_version = ""; got_sha = ""
      if (mode == "pin" && index(line[hit], "#{") == 0) sub(/"[^"]*"/, "\"" url "\"", line[hit])
      for (i = hit - 1; i >= 1 && line[i] !~ boundary; i--) visit(i)
      for (i = hit + 1; i <= NR && line[i] !~ boundary; i++) visit(i)
      if (mode == "read") {
        u = value(line[hit]); gsub(/#[{]version[}]/, got_version, u)
        print u "|" (got_version != "" ? got_version : tag_version(u)) "|" got_sha
      }
    }
    if (mode == "read") { if (!n) print "" }
    else for (i = 1; i <= NR; i++) print line[i]
  }'

# Downloads ASSET from the release and pins every block of FILE whose url
# names it, then reads the blocks back and fails unless each says exactly what
# was written. A missing asset warns and leaves the block untouched, so a release
# that is still uploading, or that carries one platform only, can never leave
# a block half-pinned to a checksum that was never computed.
#   pin FILE MATCH_RE ASSET
pin() {
  local file="$1" match_re="$2" asset="$3" url sum got
  url="https://github.com/${REPO}/releases/download/${TAG}/${asset}"
  if ! curl -fsSL ${AUTH[@]+"${AUTH[@]}"} -o "$TMP/$asset" "$url"; then
    echo "    WARN: ${asset} not in ${TAG}; its block in ${file##*/} is left as is"
    return 0
  fi
  sum="$(sha256 "$TMP/$asset")"
  awk -v mode=pin -v match_re="$match_re" -v url="$url" \
      -v version="$VERSION" -v sum="$sum" "$BLOCK_AWK" "$file" > "$TMP/rewrite"
  cat "$TMP/rewrite" > "$file"
  got="$(awk -v mode=read -v match_re="$match_re" "$BLOCK_AWK" "$file")"
  if [ -z "$got" ] || printf '%s\n' "$got" | grep -qvxF "${url}|${VERSION}|${sum}"; then
    echo "ERROR: ${file##*/}: a block whose url matches ${match_re} was not pinned." >&2
    echo "       wanted: ${url}|${VERSION}|${sum}" >&2
    echo "       found:  ${got:-no such block}" >&2
    echo "       The file no longer has the layout this script rewrites; fix one or the other." >&2
    exit 1
  fi
  echo "    ${asset}: ${sum}"
}

# erebine-eim and erebine-eem were erebine-eim-agent and erebine-eem-agent
# before 2.10, and releases from 2.10 publish both names. A block that still
# downloads the old name is the same platform's block, so it is matched too
# and moves to the new name with the first release that carries it.
for name in erectl erebine-eim erebine-eem; do
  echo "==> ${name} (${TAG})"
  for platform in Darwin-arm64 Linux-x86_64 Linux-aarch64; do
    pin "$FORMULAE/${name}.rb" "^${name}(-agent)?-${platform}\$" "${name}-${platform}"
  done
done

# The DMG's file name carries the version with its v (Erebine-Desktop-v4.3.0.dmg),
# so the block is found by the name's shape rather than by the name itself.
FORMULAS_TAG="$TAG"
if [ -n "$DESKTOP_TAG" ]; then
  echo "==> erebine-desktop cask (${DESKTOP_TAG})"
  TAG="$DESKTOP_TAG" VERSION="${DESKTOP_TAG#desktop-macos-v}"
  pin "$CASK" '^Erebine-Desktop-.*[.]dmg$' "Erebine-Desktop-v${VERSION}.dmg"
  TAG="$FORMULAS_TAG"
else
  echo "    WARN: no desktop-macos release yet; the cask is left as is"
fi

# Tell a GitHub Actions caller which tag was pinned, so the commit can name it.
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "tag=${TAG}" >> "$GITHUB_OUTPUT"
fi

echo "==> done (${TAG}); check the warnings above, then review and commit Formula/ and Casks/"
