#!/bin/sh
set -eu
docker rm -f pg-khuyen-mai >/dev/null 2>&1 || :
docker run -d --name pg-khuyen-mai --restart unless-stopped \
  -p 5434:5432 -v pgdata-km:/var/lib/postgresql/data \
  -e POSTGRES_DB=khuyenmai -e POSTGRES_USER=km -e POSTGRES_PASSWORD=km2026 \
  postgres:16-alpine
