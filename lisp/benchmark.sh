#!/bin/bash

source ../helpers.sh

echo -n "Lisp (Common) - "
sbcl --version
compile sbcl --noinform --non-interactive --eval '
  (dolist (f (list "cell.lisp" "world.lisp" "play.lisp"))
    (with-open-file (s f)
      (loop until (eq (read s nil s) s))))'
benchmark sbcl --script play.lisp
