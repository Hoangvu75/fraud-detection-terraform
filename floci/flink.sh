#!/usr/bin/env bash
# Puts Flink's own page on http://localhost:8081. Run it again after the application has restarted.
# By address, not by name: the name Floci gives the container is longer than DNS allows.
set -euo pipefail
application=${1:-card-1h}
container=$(docker ps --format '{{.Names}}' | grep -- "-application-$application\$")
address=$(docker inspect "$container" --format '{{(index .NetworkSettings.Networks "fraud").IPAddress}}')
docker rm -f flink-page >/dev/null 2>&1 || true
docker run -d --name flink-page --network fraud -p 127.0.0.1:8081:8081 alpine/socat:1.8.0.3 \
  tcp-listen:8081,fork,reuseaddr "tcp:$address:8081" >/dev/null
echo http://localhost:8081
