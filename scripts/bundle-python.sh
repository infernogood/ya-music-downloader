#!/usr/bin/env bash
# Package a relocatable CPython runtime without host site-packages.
set -euo pipefail
resources=${1:?missing Electron resources directory}
runtime="$resources/python"
uv python install 3.14.9
python=$(uv python find --managed-python 3.14.9)
prefix=$(dirname "$(dirname "$python")")
mkdir -p "$runtime/bin" "$runtime/lib"
cp "$python" "$runtime/bin/python3.14"
cp "$prefix/lib/libpython3.14.so.1.0" "$runtime/lib/"
tar -C "$prefix/lib" --exclude=site-packages --exclude=__pycache__ -cf - python3.14 |
  tar -C "$runtime/lib" -xf -
uv pip install --python "$runtime/bin/python3.14" --only-binary :all: \
  --target "$runtime/lib/python3.14/site-packages" -r requirements-linux.txt
(
  cd "$resources"
  env -i PYTHONNOUSERSITE=1 python/bin/python3.14 -B -m ymd.ipc --help >/dev/null
)
