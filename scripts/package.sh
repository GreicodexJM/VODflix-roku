#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p dist
rm -f dist/vodflix-roku.zip
zip -r -q dist/vodflix-roku.zip manifest source components images
echo "Paquete listo: $ROOT/dist/vodflix-roku.zip"
unzip -l dist/vodflix-roku.zip | tail -n 12
