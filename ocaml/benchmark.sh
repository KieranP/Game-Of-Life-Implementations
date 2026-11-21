#!/bin/bash

source ../helpers.sh

echo "OCaml - ocamlopt $(ocamlopt -version)"
compile ocamlopt -I +runtime_events runtime_events.cmxa -o play cell.ml world.mli world.ml play.ml
benchmark ./play
