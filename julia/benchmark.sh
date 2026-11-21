#!/bin/bash

source ../helpers.sh

echo -n "Julia - "
julia --version | head -n 1
compile julia -e '
  using Base.JuliaSyntax: parseall, SyntaxNode
  for f in ARGS
    parseall(SyntaxNode, read(f, String); filename=f)
  end' cell.jl world.jl play.jl
benchmark julia -O3 play.jl
