#!/bin/bash

source ../helpers.sh

echo -n "Bend - "
bend version | head -n 1
compile bend play.bend -o play
benchmark ./play
