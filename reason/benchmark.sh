#!/bin/bash

source ../helpers.sh

echo -n "Reason - refmt "
opam exec -- refmt --version | awk '{print $2}'
compile opam exec -- ocamlopt -pp "refmt --print=binary" -I +runtime_events runtime_events.cmxa -o play -impl cell.re -intf world.rei -impl world.re -impl play.re
benchmark ./play
