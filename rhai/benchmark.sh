#!/bin/bash

source ../helpers.sh

echo -n "Rhai - "
cargo tree --package rhai --depth 0
compile cargo build --release
compile ./target/release/play --check
benchmark ./target/release/play
