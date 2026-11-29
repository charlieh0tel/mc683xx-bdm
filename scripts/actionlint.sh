#!/bin/bash
#
# Runs actionlint on the workflows, and with it shellcheck on each run:
# step.  Fetches actionlint's release into target/ the first time, its
# checksum checked, for Linux on x86_64 or aarch64.
#
# usage: actionlint.sh [ACTIONLINT_ARGUMENT...]

set -euo pipefail

readonly VERSION=1.7.12
readonly RELEASES=https://github.com/rhysd/actionlint/releases/download
# The release's SHA-256 checksums, by platform
# (actionlint_VERSION_checksums.txt).
declare -rA SHA256=(
  [linux_amd64]=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8
  [linux_arm64]=325e971b6ba9bfa504672e29be93c24981eeb1c07576d730e9f7c8805afff0c6
)

# Prints an error to stderr and exits.
# Arguments:
#   The message.
die() {
  echo "actionlint.sh: $*" >&2
  exit 1
}

# Prints the platform's name as actionlint's releases have it.
platform() {
  local os machine
  os=$(uname -s)
  machine=$(uname -m)
  case ${os}/${machine} in
    Linux/x86_64) echo linux_amd64 ;;
    Linux/aarch64) echo linux_arm64 ;;
    *) die "no checksum for ${os} ${machine}" ;;
  esac
}

main() {
  local top dir binary
  top=$(git rev-parse --show-toplevel)
  dir=${top}/target/actionlint-${VERSION}
  binary=${dir}/actionlint
  if [[ ! -x ${binary} ]]; then
    local name tarball
    name=$(platform)
    tarball=${dir}/actionlint_${VERSION}_${name}.tar.gz
    mkdir -p "${dir}"
    curl -sSfL -o "${tarball}" "${RELEASES}/v${VERSION}/${tarball##*/}"
    echo "${SHA256[${name}]}  ${tarball}" | sha256sum -c --quiet - \
      || die "${tarball}: checksum mismatch"
    tar -xzf "${tarball}" -C "${dir}" actionlint
    rm "${tarball}"
  fi
  cd "${top}"
  "${binary}" "$@"
}

main "$@"
