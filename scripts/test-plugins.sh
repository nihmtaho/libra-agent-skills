#!/usr/bin/env bash
# Run the plugin package and guardrail tests. Used by scripts/test.sh in T6.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
# The adapters are TypeScript; a syntax error there otherwise ships green.
[ -x node_modules/.bin/tsc ] && node_modules/.bin/tsc --noEmit
node scripts/test-plugins.mjs
