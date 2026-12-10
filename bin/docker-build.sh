#!/usr/bin/env bash
set -e

# build control, node and setup images

docker build \
       -t jepsen-control-node \
       ../jepsen-control-node

docker build \
       -t jepsen-db-node \
       ../jepsen-db-node

docker build \
       -t jepsen-setup-node \
       ../jepsen-setup-node

echo
echo "pruning docker images..."
echo
docker image prune --force > /dev/null

echo
echo "jepsen-control-node, jepsen-db-node, and jepsen-setup-node images have been built"
