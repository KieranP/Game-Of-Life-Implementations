#!/bin/bash

source ../helpers.sh

echo -n "Koto - "
cargo tree --package koto --depth 0
compile cargo build --release
compile ./target/release/play --check
benchmark ./target/release/play
