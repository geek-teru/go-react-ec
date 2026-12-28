-include .env
export

SERVICE ?= member-api

api-dev: ## API をホットリロードで起動（air）
	cd api && go tool air -tmp_dir "tmp/$(SERVICE)" \
		-build.cmd "go build -o ./tmp/$(SERVICE)/server ./services/$(SERVICE)/cmd/server" \
		-build.entrypoint "./tmp/$(SERVICE)/server"

migrate-up: ## マイグレーションを適用
	cd api && go run ./services/$(SERVICE)/cmd/migrate up

migrate-down: ## 1つ戻す
	cd api && go run ./services/$(SERVICE)/cmd/migrate down

migrate-status: ## 適用状況を見る
	cd api && go run ./services/$(SERVICE)/cmd/migrate status

test: ## ユニットテスト
	cd api && go test ./...

e2e: ## API の E2E（Docker が必要。testcontainers がコンテナを起動する）
	cd api && go test -tags=e2e -count=1 ./services/$(SERVICE)/e2e/...

.PHONY: up down api-dev web-dev migrate-up migrate-down migrate-status test e2e lint fmt psql

up: ## Postgres と stripe-mock を起動
	docker compose up -d --wait

down: ## 停止（データは残す。消すなら docker compose down -v）
	docker compose down

web-dev: ## UI を起動（後続タスクで実装）
	@echo "TODO: cd web && npm run dev"

lint: ## 静的解析（golangci-lint）
	cd api && golangci-lint run ./...

fmt: ## 整形（gofmt + goimports）
	cd api && golangci-lint fmt ./...

psql: ## psql で接続
	docker compose exec db psql -U local -d local