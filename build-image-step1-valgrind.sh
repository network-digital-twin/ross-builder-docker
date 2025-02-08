#!/bin/bash
# Load variables from the config file
. ./version.conf 

echo "-------- Start building image ross-builder-base:${BASE_TAG_VALGRIND} --------"
docker build -t "ross-builder-base:${BASE_TAG_VALGRIND}" -f Dockerfile.valgrind.base .
