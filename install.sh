#!/bin/sh
# Installs pg-ts-proxy:
#   curl -fsSL https://raw.githubusercontent.com/fordnox/pg-ts-proxy/main/install.sh | sh
#
# Optional environment variables (set them on the `sh` side of the pipe):
#   PG_TS_PROXY_INSTALL_DIR  where to install (default: /usr/local/bin)
#   PG_TS_PROXY_REF          branch, tag or commit to install (default: main)
set -eu

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

download() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$2" "$1"
  else
    die "curl or wget is required."
  fi
}

# Everything runs from main, called on the last line, so a download of this
# script that is cut off partway does nothing.
main() {
  dir="${PG_TS_PROXY_INSTALL_DIR:-/usr/local/bin}"
  ref="${PG_TS_PROXY_REF:-main}"
  url="https://raw.githubusercontent.com/fordnox/pg-ts-proxy/${ref}/pg-ts-proxy"
  dest="${dir}/pg-ts-proxy"

  command -v bash >/dev/null 2>&1 || die "pg-ts-proxy needs bash. Install it and try again."
  # shellcheck disable=SC2016
  bash -c '((BASH_VERSINFO[0] >= 4))' || die "pg-ts-proxy needs bash 4 or newer."

  tmp="$(mktemp)"
  trap 'rm -f "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM

  printf 'Downloading %s\n' "$url"
  download "$url" "$tmp" || die "Download failed: ${url}"
  [ -s "$tmp" ] && bash -n "$tmp" || die "The downloaded file is not a valid script."

  # Use sudo only when this user can't write to the target directory.
  sudo=""
  if [ -d "$dir" ]; then
    [ -w "$dir" ] || sudo="sudo"
  else
    mkdir -p "$dir" 2>/dev/null || sudo="sudo"
  fi
  if [ -n "$sudo" ]; then
    command -v sudo >/dev/null 2>&1 || die "Can't write to ${dir}. Run as root or set PG_TS_PROXY_INSTALL_DIR."
    printf 'Installing to %s (needs sudo)\n' "$dir"
    sudo mkdir -p "$dir"
  fi
  $sudo install -m 0755 "$tmp" "$dest"

  printf 'Installed %s\n' "$dest"
  for cmd in docker tailscale; do
    command -v "$cmd" >/dev/null 2>&1 || printf 'Warning: %s was not found; pg-ts-proxy needs it to run.\n' "$cmd" >&2
  done
  case ":${PATH}:" in
    *":${dir}:"*) printf 'Run: pg-ts-proxy help\n' ;;
    *) printf 'Note: %s is not on your PATH.\n' "$dir" ;;
  esac
}

main "$@"
