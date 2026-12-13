#!/usr/bin/env bash
set -euo pipefail
version=v4.3.2
case "$(uname -s):$(uname -m)" in
  Linux:x86_64) platform=linux-amd64 ;;
  Linux:aarch64|Linux:arm64) platform=linux-arm64 ;;
  Darwin:x86_64) platform=darwin-amd64 ;;
  Darwin:arm64) platform=darwin-arm64 ;;
  *) echo 'Unsupported platform.' >&2; exit 1 ;;
esac
command -v curl >/dev/null
command -v python3 >/dev/null
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
archive="helm-${version}-${platform}.tar.gz"
curl -fsSL "https://get.helm.sh/$archive" -o "$work/$archive"
curl -fsSL "https://get.helm.sh/$archive.sha256sum" -o "$work/checksum"
python3 - "$work/$archive" "$work/checksum" <<'PY'
import hashlib, pathlib, sys
p, checksum = map(pathlib.Path, sys.argv[1:])
expected = checksum.read_text().split()[0].lower()
actual = hashlib.sha256(p.read_bytes()).hexdigest()
if actual != expected:
    sys.exit('Helm checksum verification failed.')
PY
tar -xzf "$work/$archive" -C "$work"
mkdir -p "$HOME/.local/bin"
install -m 0755 "$work/$platform/helm" "$HOME/.local/bin/helm"
printf 'Helm %s installed at %s/.local/bin/helm\n' "$version" "$HOME"
