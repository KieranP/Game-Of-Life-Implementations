#!/bin/bash

source ../helpers.sh

echo -n "PHP - Zend (w/o JIT) - "
php --version | head -n 1
compile php -l cell.php world.php play.php
benchmark php play.php

echo ""

echo -n "PHP - Zend (w/ JIT) - "
php --version | head -n 1
benchmark php -c jit.ini play.php
