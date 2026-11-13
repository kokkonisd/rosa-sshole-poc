#!/usr/bin/env bash

## Run a Docker container with the ASE'26 Lily artifact image.
## The name of the Docker image is specified by the IMAGE file.
## The version of the Docker image is specified by the VERSION file.


set -e

docker run -ti --rm \
    --name lily-ase26-artifact \
    --publish 4000:4000 \
    --tmpfs /root/scratch:size=16g \
    "$(cat IMAGE):$(cat VERSION)"
