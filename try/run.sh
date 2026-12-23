#!/usr/bin/env bash
# Chạy thử RAVENO (app + backend + PostgreSQL) trong GitHub Codespaces.
# Dùng: bash try/run.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PORT=3000
if [ -n "${CODESPACE_NAME:-}" ]; then
  URL="https://${CODESPACE_NAME}-${PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
else
  URL="http://localhost:${PORT}"
fi

if [ -z "${DATABASE_URL:-}" ]; then
  echo "1/4 Bật PostgreSQL…"
  docker start raveno-pg >/dev/null 2>&1 || docker run -d --name raveno-pg \
    -e POSTGRES_PASSWORD=raveno -e POSTGRES_DB=raveno -p 5432:5432 postgres:18 >/dev/null
  # Hỏi qua TCP: lúc khởi tạo, Postgres chỉ nghe socket nội bộ.
  until docker exec raveno-pg pg_isready -h 127.0.0.1 -U postgres -d raveno >/dev/null 2>&1; do sleep 1; done
  export DATABASE_URL="postgres://postgres:raveno@localhost:5432/raveno"
fi

echo "2/4 Tải bản web của app…"
WEB="${RAVENO_WEB:-/tmp/raveno-web}"
if [ ! -f "$WEB/main.dart.api.js" ]; then
  rm -rf "$WEB"
  git clone -q --depth 1 -b web-build https://github.com/PAHyi-AI/RAVENO "$WEB"
fi

echo "3/4 Cài thư viện backend và nạp dữ liệu…"
export PORT PUBLIC_BASE_URL="$URL"
export JWT_SECRET="${JWT_SECRET:-$(openssl rand -hex 32)}"
(cd backend && npm install --silent --no-fund --no-audit && npm run --silent db:setup)

echo "4/4 Chạy…"
exec node try/serve.mjs "$WEB"
