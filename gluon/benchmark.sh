#!/bin/bash

source ../helpers.sh

echo -n "Gluon - "
cargo tree --depth 1 --prefix none | grep '^gluon '
compile cargo build --release
compile ./target/release/play --check
benchmark ./target/release/play
