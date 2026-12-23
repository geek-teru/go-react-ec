# go-react-ec

自己学習用の EC サイト。API と画面をドメインごとのサービスに分けたモノレポで、AWS（ECS on Fargate）で動かす。
API は Go（Echo + GORM）、画面は React Router v7。カート・クーポン・ポイント・決済（Stripe テストモード）を実装し、Go のテストと API の E2E テストを厚く書く。

> **移行中**: いまのリポジトリは分割前の構成（`api/` 直下に 1 サービス）。この README はサービス分割後の構成を書いていて、まだ無いものには「予定」と付けている。

## 構成の概要

![AWS 構成図](doc/architecture.png)

- ALB（HTTPS）がパスで API 5 つ・画面 4 つの ECS サービスに振り分ける（[サービス一覧](#サービス一覧)）
- サービス間は Service Connect（名前空間 `go-react-ec.local`）で `http://<name>-api:8080` の内部 API `/internal/*` を呼ぶ。内部 API は ALB に出さない
- DB は Aurora Serverless v2 の 1 クラスターに、サービスごとの DB（`<name>_db`）とユーザー（`<name>_app`）を置く。他サービスの DB は参照しない
- セッションは Cookie `sid` にランダムな ID を入れ、中身は ElastiCache for Valkey Serverless に置く（TTL 30 日、スライディング）。検証は member-api の `/internal/sessions/verify`
- 注文・決済は order-api が指揮する Saga。金額計算とクーポン・ポイントの予約・確定・取り消しは promotion-api が持つ

| 図                                                                                | 内容                                                                      |
| --------------------------------------------------------------------------------- | ------------------------------------------------------------------------- |
| [doc/architecture.drawio](doc/architecture.drawio)（[PNG](doc/architecture.png)） | AWS 構成図。未構築のものは破線                                            |
| [doc/sequence/session.html](doc/sequence/session.html)                            | セッションの発行と検証（ログイン・認証が要る API の呼び出し・ログアウト） |
| [doc/sequence/checkout-saga.html](doc/sequence/checkout-saga.html)                | 注文・決済の Saga（補償の流れを含む）                                     |

## 技術スタック

| 区分       | 採用                                                                                                                      |
| ---------- | ------------------------------------------------------------------------------------------------------------------------- |
| API        | Go 1.27 / Echo / GORM、マイグレーションは goose（SQL ファイル）                                                           |
| 画面       | React Router v7（framework mode）/ TypeScript / Tailwind CSS、pnpm workspace（予定）                                      |
| 認証       | メール + パスワード（bcrypt）、Valkey に置く Cookie セッション                                                            |
| 決済       | Stripe テストモード（ローカル・E2E は stripe-mock）                                                                       |
| テスト     | testing + testify / testcontainers-go、画面は Vitest + Testing Library（予定）                                            |
| Lint・整形 | golangci-lint（標準 + errorlint / gosec / revive、gofmt / goimports）                                                     |
| インフラ   | AWS: VPC / ALB / ECS on Fargate / Service Connect / Aurora Serverless v2 / ElastiCache for Valkey Serverless（Terraform） |
| CI/CD      | GitHub Actions（OIDC で AWS にログイン）                                                                                  |
| 開発ツール | mise（Go / Node / goose / golangci-lint）、Docker Compose                                                                 |

## ディレクトリ構成

```
.
├── api/                    API（Go）。go.mod は全サービスで 1 つ
│   ├── go.mod
│   ├── Dockerfile          全サービス共通。ビルドするサービスは引数で選ぶ（予定）
│   ├── pkg/                サービス共通の Go パッケージ（migrate・auth は予定）
│   │   └── db/  httpserver/  migrate/  auth/（RequireAuth）  testutil/
│   └── services/           （予定）
│       └── <name>-api/     member / catalog / cart / promotion / order
│           ├── cmd/        server・migrate
│           ├── internal/   サービス固有のコード（config・handler など）
│           ├── db/migrations/  goose の SQL
│           └── e2e/
├── web/                    画面（pnpm workspace）（予定）
│   ├── apps/               member / catalog / cart / checkout
│   └── packages/           ui（共通 UI）/ api-client（API 呼び出し）
├── infra/                  Terraform（environments/prod、modules/network・alb・rds・ecs_base・ecs_member_api）
├── doc/                    構成図・シーケンス図・tips
├── .github/                GitHub Actions（ビルド・デプロイ・Terraform）
├── docker-compose.yml      ローカルのミドルウェア
├── Makefile                開発コマンドの入口
└── mise.toml               ツールのバージョン
```

### Go のモジュールの方針

- `go.mod` は `api/` に 1 つだけ置き、`pkg/` と全サービスで共有する。ライブラリの版は全サービスでそろえる
- ビルドとデプロイはサービスごとに行う
- サービス固有のコードは `services/<name>-api/internal/` に置く。他サービスからの import は Go の `internal` の仕組みでコンパイルエラーになる

## サービス一覧

### API

| サービス      | 役割                                         | ALB のパス                                            | DB             | Service Connect | ローカルのポート |
| ------------- | -------------------------------------------- | ----------------------------------------------------- | -------------- | --------------- | ---------------- |
| member-api    | 会員登録・ログイン・セッションの検証         | `/api/auth/*` `/api/me`                               | `member_db`    | `member-api`    | 8081             |
| catalog-api   | カテゴリ・商品                               | `/api/categories` `/api/products*`                    | `catalog_db`   | `catalog-api`   | 8082             |
| cart-api      | カート                                       | `/api/cart*`                                          | `cart_db`      | `cart-api`      | 8083             |
| promotion-api | クーポン・ポイント・金額計算                 | `/api/coupons/*` `/api/points*` `/api/checkout/quote` | `promotion_db` | `promotion-api` | 8084             |
| order-api     | 注文・決済（Saga の指揮）・Stripe の Webhook | `/api/orders*` `/api/webhooks/stripe`                 | `order_db`     | `order-api`     | 8085             |

- Service Connect の URL は `http://<name>-api:8080`。内部 API は `/internal/*` で、ALB には出さない
- DB のユーザーは `<name>_app`。FK はサービスの中だけに張る

### 画面

| サービス     | 役割                           | ALB のパス                               | ローカルのポート |
| ------------ | ------------------------------ | ---------------------------------------- | ---------------- |
| web-member   | ログイン・会員登録・アカウント | `/login` `/signup` `/logout` `/account*` | 3001             |
| web-catalog  | トップ・商品一覧・商品詳細     | 下記以外すべて（`/`、`/products/*`）     | 3002             |
| web-cart     | カート                         | `/cart*`                                 | 3003             |
| web-checkout | 購入・注文履歴・マイページ     | `/checkout*` `/orders*` `/mypage`        | 3004             |

- 各画面の静的ファイルは `/static/<app>/*`（例: `/static/cart/*` は web-cart）
- 画面は DB を持たない。API は ALB のパスか Service Connect で呼ぶ

## ローカルでの起動

### 必要なもの

- [mise](https://mise.jdx.dev/)
- Docker（Compose v2）

### docker-compose.yml のサービス

| サービス    | 用途                                                 | ポート                        | 状態                        |
| ----------- | ---------------------------------------------------- | ----------------------------- | --------------------------- |
| db          | PostgreSQL 17（サービスごとの DB を作る）            | 5432                          | あり（DB を分けるのは予定） |
| stripe-mock | Stripe API のモック                                  | 12111（HTTP）/ 12112（HTTPS） | あり                        |
| valkey      | セッションの保存先                                   | 6379                          | 予定                        |
| caddy       | ALB の代わり。ALB と同じパスで各サービスに振り分ける | 8000                          | 予定                        |

### いまの起動手順（分割前の `api/`）

```bash
mise install            # Go / Node / goose / golangci-lint
cp .env.example .env
make up                 # db と stripe-mock
make migrate-up
make api-dev            # API をホットリロード（air）で起動。http://localhost:8080
```

### 分割後の起動手順（予定）

1. `make up` で db・valkey・stripe-mock・caddy を起動する
2. 各 API のマイグレーションを適用する
3. 動かしたい API（8081〜8085）と画面（3001〜3004）をそれぞれ起動する
4. ブラウザは <http://localhost:8000>（caddy）を開く。ALB と同じパスで各サービスに届く

サービスごとの make のターゲット（起動・マイグレーション・テスト）は、`api/services/` へ移すときに決める。

### Make コマンド

| コマンド                                                        | 内容                                                   | 状態 |
| --------------------------------------------------------------- | ------------------------------------------------------ | ---- |
| `make up` / `make down`                                         | compose のサービスの起動 / 停止（データは残す）        | あり |
| `make api-dev`                                                  | `api/` をホットリロード（air）で起動                   | あり |
| `make migrate-up` / `make migrate-down` / `make migrate-status` | `api/` のマイグレーションの適用 / 1 つ戻す / 状況      | あり |
| `make lint` / `make fmt`                                        | 静的解析 / 整形（golangci-lint）                       | あり |
| `make e2e`                                                      | `api/` の E2E（testcontainers が Postgres を起動する） | あり |
| `make test`                                                     | ユニットテスト                                         | 予定 |
| `make web-dev`                                                  | 画面の開発サーバー                                     | 予定 |

## デプロイ

### いまの流れ

GitHub Actions を手で実行する（`workflow_dispatch`）。分割前の `api/` の 1 サービスが対象。

| ワークフロー                                                                        | 内容                                                                    |
| ----------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `api-build-deploy`                                                                  | イメージをビルドして ECR に push し、ECS のタスク定義を更新してデプロイ |
| `api-build-only` / `api-deploy-only`                                                | ビルドだけ / デプロイだけ                                               |
| `terraform-plan` / `terraform-apply` / `terraform-destroy` / `terraform-state-list` | `infra/` の Terraform                                                   |

### 分割後の流れ（予定）

main へのマージで、変更のあったサービスだけを次の順に流す。

1. **ビルド** — 変更のあったサービス（`api/services/<name>-api/`・`web/apps/<app>/`）のイメージをビルドし、ECR に push する。共通の `api/pkg/`・`api/go.mod`・`web/packages/` が変わったら、依存するサービスすべてを対象にする
2. **マイグレーション** — API は同じイメージの `/app/migrate up` を ECS のタスクとして実行し、サービスの DB に適用する
3. **デプロイ** — タスク定義を新しいイメージで更新し、ECS サービスをデプロイする
