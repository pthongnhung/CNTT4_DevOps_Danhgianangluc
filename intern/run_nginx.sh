#!/bin/sh
set -eu
site=$(CDPATH= cd -- "$(dirname -- "$0")/site" && pwd)
docker rm -f trang-gioi-thieu >/dev/null 2>&1 || :
docker run -d --name trang-gioi-thieu --restart unless-stopped \
  -p 8082:80 -v "$site:/usr/share/nginx/html:ro" nginx:1.27-alpine
