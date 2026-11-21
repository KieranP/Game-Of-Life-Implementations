#!/bin/bash

source ../helpers.sh

echo -n "Groovy - "
groovy --version | head -n 1
compile groovyc --compile-static -d classes Cell.groovy World.groovy Play.groovy
benchmark groovy --compile-static Play
