#!/bin/bash

source ../helpers.sh

echo -n "Lua - PUC-Rio Lua - "
lua -v | head -n 1
compile luac -p cell.lua world.lua play.lua
benchmark lua play.lua

echo ""

echo -n "Lua - LuaJIT - "
luajit -v | head -n 1
for f in cell.lua world.lua play.lua; do compile luajit -b "$f" /dev/null; done
benchmark luajit -O3 play.lua
