#!/bin/sh
# Development objects already contain machine code. Leave out the release map and the size passes.
exec "${BONES_WASM_LD:-wasm-ld}" "$@" --strip-all --allow-undefined-file="$BONES_IMPORTS"
