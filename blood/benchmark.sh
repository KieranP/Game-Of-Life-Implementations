#!/bin/bash

source ../helpers.sh

echo -n "Blood - "
blood --version | awk '{print $2}'
compile blood build -o play
benchmark ./play
