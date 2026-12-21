#!/usr/bin/env bash
# Starts an image the way k3s runs it (read-only, no capabilities) and
# compares the pages it serves with the files here: ./smoke-test.sh IMAGE
set -euo pipefail
cd "$(dirname "$0")"

id=$(docker run -d --read-only --tmpfs /tmp --cap-drop ALL -p 127.0.0.1::8080 "$1")
trap 'docker logs "$id"; docker rm -f "$id" >/dev/null' EXIT
url="http://$(docker port "$id" 8080)"

curl -fsS --retry 10 --retry-all-errors --retry-delay 1 "$url/" | cmp - index.html
