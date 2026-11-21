#!/bin/bash

source ../helpers.sh

echo -n "R - "
Rscript --version 2>&1 | head -n 1
compile Rscript -e 'for (f in c("cell.r", "world.r", "play.r")) parse(f)'
benchmark Rscript play.r
