#!/bin/sh
set -eu

init_service() {
  service_id=$1
  app_pw=$2

  set -- \
    --username "$POSTGRES_USER" \
    --dbname "$POSTGRES_DB" \
    --set ON_ERROR_STOP=1 \
    --set "service_id=$service_id" \
    --set "app_pw=$app_pw" \
    --file /docker-entrypoint-initdb.d/sql/init.sql

  # DB_HOST が指定されている場合はホストを設定。パスワードは PGPASSWORD 環境変数を自動で読み込む。
  if [ -n "${DB_HOST:-}" ]; then
    set -- --host "$DB_HOST" "$@"
  fi

  psql "$@"
}

# member_app データベースとロールを初期化
init_service member "$MEMBER_DB_PASSWORD"

# catalog
init_service catalog "$CATALOG_DB_PASSWORD"

# cart
init_service cart "$CART_DB_PASSWORD"

# promotion
init_service promotion "$PROMOTION_DB_PASSWORD"

# order
init_service order "$ORDER_DB_PASSWORD"
