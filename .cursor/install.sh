#!/usr/bin/env bash
# Idempotent Cloud Agent install for SillyTavern and the Multihog D&D Framework extension.
# Safe to run repeatedly and safe when the companion extension repo is not checked out.
set -euo pipefail

cd "$(dirname "$0")/.."
ST_ROOT="$PWD"

echo "*** Installing SillyTavern dependencies ***"
npm install --no-audit --no-fund --loglevel=error --no-progress

echo "*** Installing SillyTavern test dependencies ***"
(cd tests && npm install --no-audit --no-fund --loglevel=error --no-progress)

# The Multihog D&D Framework lives in a sibling repository. When it is checked out
# (multi-repo workspace or a repositoryDependencies clone), install its dependencies
# and link it into SillyTavern's global third-party extensions directory so the app
# loads it. This block is best-effort: the core SillyTavern setup must never fail on it.
EXT_NAME="SillyTavern-MultihogDnDFramework"
EXT_DIR="$(cd .. && pwd)/${EXT_NAME}"
THIRD_PARTY_DIR="${ST_ROOT}/public/scripts/extensions/third-party"

if [ -d "$EXT_DIR" ]; then
    echo "*** Installing Multihog D&D Framework extension dependencies ***"
    if (cd "$EXT_DIR" && npm ci --no-audit --no-fund --loglevel=error --no-progress); then
        mkdir -p "$THIRD_PARTY_DIR"
        ln -sfn "$EXT_DIR" "${THIRD_PARTY_DIR}/${EXT_NAME}"
        echo "*** Linked ${EXT_NAME} into ${THIRD_PARTY_DIR} ***"
    else
        echo "!!! Extension dependency install failed; SillyTavern will still run without it."
    fi
else
    echo "*** Companion extension not found at ${EXT_DIR}; skipping (SillyTavern runs standalone). ***"
fi

echo "*** Install complete ***"
