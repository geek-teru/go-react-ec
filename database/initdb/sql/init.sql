-- 必須の psql 変数:
--   service_id  サービス識別子
--   app_pw      アプリ用パスワード

-- アプリ用ロール名 "${service_id}_app"
\set app_role :service_id '_app'
-- アプリ用データベース名 "${service_id}_app"
\set db_name :service_id '_db' 

SELECT format('CREATE ROLE %I LOGIN', :'app_role')
WHERE NOT EXISTS (
  SELECT 1 FROM pg_roles WHERE rolname = :'app_role'
) \gexec

ALTER ROLE :"app_role" WITH LOGIN PASSWORD :'app_pw';

GRANT :"app_role" TO CURRENT_USER WITH SET TRUE;

SELECT format(
  'CREATE DATABASE %I OWNER %I',
  :'db_name',
  :'app_role'
)
WHERE NOT EXISTS (
  SELECT 1 FROM pg_database WHERE datname = :'db_name'
) \gexec

REVOKE CONNECT, TEMPORARY ON DATABASE :"db_name" FROM PUBLIC;
GRANT CONNECT, TEMPORARY ON DATABASE :"db_name" TO :"app_role";