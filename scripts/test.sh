#!/usr/bin/env bash
set -e

echo "Running ChronoVault tests..."
cargo test --manifest-path contracts/ttl_vault/Cargo.toml
echo "All tests passed."
