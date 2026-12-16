#!/usr/bin/env bash
# Everything the repo claims about itself, in one command.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
bash "$here/check.sh"
bash "$here/test-check-docs.sh"
bash "$here/test-routing.sh"
node "$here/check-routing-rank.mjs"
bash "$here/../evals/run.sh"
bash "$here/test-plugins.sh"
bash "$here/test-install.sh"
