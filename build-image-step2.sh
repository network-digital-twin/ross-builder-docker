#!/bin/bash
# Load variables from the config file
. ./version.conf 

echo "-------- Start building image ross-builder:${ROSS_TAG} --------"
docker build --build-arg "VERSION=${BASE_TAG}" -t "ross-builder:${ROSS_TAG}" -f Dockerfile .
