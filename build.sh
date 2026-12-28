#!/bin/sh
set -eu
rev=159309a8d1ba7d51b504cb08f02e74af7627c785
mkdir source
git init -q source
git -C source fetch --quiet --depth=1 --no-tags https://github.com/andreasmolnardev/dashwise.git "$rev"
test "$(git -C source rev-parse FETCH_HEAD)" = "$rev"
git -C source checkout -q --detach FETCH_HEAD
docker build -t local/dashwise:0.5 .
