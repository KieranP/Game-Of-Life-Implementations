#!/bin/bash

source ../helpers.sh

echo -n "Nax - "
nax --version | awk '{print $2}'
compile nax build -o play play.n
benchmark ./play
