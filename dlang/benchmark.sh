#!/bin/bash

source ../helpers.sh

echo -n "DLang - "
ldc2 --version | head -n 1 | sed 's/:$//'
compile ldc2 -O3 --release --boundscheck=on -of=play *.d
benchmark ./play
