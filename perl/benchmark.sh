#!/bin/bash

source ../helpers.sh

echo -n "Perl - "
perl --version | sed -n 2p
compile perl -c play.pl
benchmark perl play.pl
