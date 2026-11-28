#!/bin/bash
# Runs Hugo's extended edition on Netlify, with the arguments given.
#
# The site needs extended Hugo: the search index resizes images to WebP.
# Netlify's Ubuntu Noble build image installs the standard edition for
# HUGO_VERSION, which fails with "this feature is not available in your
# current Hugo version". So this downloads the extended build of the same
# version, the way .github/workflows/main.yml does for production, and runs
# that one.
#
# HUGO_VERSION comes from netlify.toml.
set -euo pipefail

: "${HUGO_VERSION:?HUGO_VERSION is not set; netlify.toml sets it}"

if hugo version 2>/dev/null | grep -q "v${HUGO_VERSION}.*+extended"; then
  exec hugo "$@"
fi

dir="$(mktemp -d)"
archive="hugo_extended_${HUGO_VERSION}_Linux-64bit.tar.gz"
echo "Installing Hugo ${HUGO_VERSION} extended..."
curl -fsSL -o "${dir}/${archive}" \
  "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/${archive}"
tar -xzf "${dir}/${archive}" -C "${dir}" hugo
"${dir}/hugo" version
exec "${dir}/hugo" "$@"
