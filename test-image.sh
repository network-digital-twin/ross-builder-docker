#!/bin/bash

# Load variables from the config file
. ./version.conf

echo "-------- Try to stop and remove the container named test-ross --------"
docker stop test-ross && docker rm test-ross

echo "-------- Start a container named test-ross based on image ross-builder-base:${BASE_TAG} --------"
echo "To run the test, once you are in the container, run: ./test-ross.sh"
docker run --name test-ross -it "ross-builder:${ROSS_TAG}"