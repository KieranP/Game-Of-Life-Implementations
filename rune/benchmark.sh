#!/bin/bash

source ../helpers.sh

echo -n "Rune - "
brew list --versions rune
compile rune check play.rn
benchmark rune run play.rn
