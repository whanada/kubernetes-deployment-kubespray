#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

uv_bin=$(command -v uv || true)
if [[ -z $uv_bin && -x $HOME/.local/bin/uv ]]; then
  uv_bin=$HOME/.local/bin/uv
fi
if [[ -z $uv_bin ]]; then
  echo 'Install uv: https://docs.astral.sh/uv/getting-started/installation/' >&2
  exit 1
fi
if [[ ! -f vendor/kubespray/requirements.txt ]]; then
  git submodule update --init --recursive
fi
[[ -f vendor/kubespray/requirements.txt ]] || { echo 'Kubespray submodule is missing.' >&2; exit 1; }

"$uv_bin" venv --clear --python 3.13 .venv
"$uv_bin" pip install --python .venv/bin/python -r vendor/kubespray/requirements.txt
printf '\nEnvironment ready: %s\n' "$(.venv/bin/python --version)"
