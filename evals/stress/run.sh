#!/usr/bin/env bash
# Full stress benchmark wrapper. Passes every argument to run.mjs.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
exec node "$here/run.mjs" "$@"
