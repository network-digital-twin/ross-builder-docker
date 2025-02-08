#!/bin/bash
# Load variables from the config file
. ./version.conf 

echo "-------- Start building image ross-builder:${ROSS_TAG_VALGRIND} --------"
docker build --build-arg "VERSION=${BASE_TAG_VALGRIND}" -t "ross-builder:${ROSS_TAG_VALGRIND}" -f Dockerfile.valgrind .
