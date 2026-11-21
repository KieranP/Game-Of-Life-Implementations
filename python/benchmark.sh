#!/bin/bash

source ../helpers.sh

echo -n "Python - CPython - "
python3 --version | head -n 1
compile python3 -m py_compile cell.py world.py play.py
benchmark python3 play.py

echo ""

echo -n "Python - PyPy3 - "
pypy3 --version | sed -n 2p
benchmark pypy3 play.py
