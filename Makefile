tests: test-go test-ts

test-go:
	go test ./...

test-ts:
	cd ts && pnpm test

# CI (panyam/ci-actions local-ci). Each job in .github/workflows/ci.yml runs one ci-<group>;
# make ci runs them all (scripts/ci.sh).
.PHONY: ci ci-go ci-ts hooks
ci:
	scripts/ci.sh all
ci-go ci-ts:
	scripts/ci.sh $(@:ci-%=%)
hooks:
	scripts/local-ci install-hook

# TS client against the real relay binary (needs Go and Node 22+)
test-interop:
	cd ts && pnpm run test:interop

# Mission #53's exercise: auth on the relay binary (allowed room, off-claim room, no token)
exercise-auth:
	cd ts && pnpm run exercise exercise/auth.exercise.ts

# Mission #54's exercise: a client evicted as a slow consumer rejoins; after a relay restart both report the session gone
exercise-reconnect:
	cd ts && pnpm run exercise exercise/reconnect.exercise.ts

# Mission #66's exercise: a client on 3s tokens refreshes them over the open socket and stays in its room; a refused refresh ends it
exercise-token-refresh:
	cd ts && pnpm run exercise exercise/token-refresh.exercise.ts

# Mission #72's exercise: an admin deny call ends a user's open connections, and allow lets them back
exercise-revoke:
	cd ts && pnpm run exercise exercise/revoke.exercise.ts

# Mission #68's exercise: the three exercises above through the prod-up stack (Caddy, TLS, the relay container, auth from env)
exercise-prod:
	./scripts/exercise-prod.sh

## Dev stack — relay + Grafana LGTM in Docker (for local development only)

dev-up: ## Build and start relay + Grafana LGTM stack
	docker compose -f deploy/dev/docker-compose.yml up -d --build
	@echo ""
	@echo "Relay:   http://localhost:8787"
	@echo "Grafana: http://localhost:3000"

dev-down: ## Stop dev stack
	docker compose -f deploy/dev/docker-compose.yml down

dev-logs: ## Tail relay logs
	docker compose -f deploy/dev/docker-compose.yml logs -f relay

dev-rebuild: ## Rebuild relay image and restart
	docker compose -f deploy/dev/docker-compose.yml up -d --build relay

## Run relay natively with OTEL → dev Grafana stack

run-otel: ## Run relay natively, ship metrics to dev Grafana
	OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 \
	OTEL_SERVICE_NAME=massrelay-dev \
	OTEL_METRICS_PROMETHEUS=true \
	go run . -port 8787

## Production stack locally (Caddy + relay, same as VPS but with localhost)

prod-up: ## Start production stack locally (Caddy + relay)
	RELAY_DOMAIN=localhost \
	RELAY_ADMIN_TOKEN=dev-admin-token \
	docker compose -f deploy/production/docker-compose.yml up -d --build
	@echo ""
	@echo "Relay:  https://localhost (self-signed cert)"
	@echo "Admin:  curl -k -H 'Authorization: Bearer dev-admin-token' https://localhost/admin/status"

prod-down: ## Stop local production stack
	docker compose -f deploy/production/docker-compose.yml down

prod-logs: ## Tail local production stack logs
	docker compose -f deploy/production/docker-compose.yml logs -f

resymlink:
	mkdir -p locallinks
	rm -Rf locallinks/*
	cd locallinks && ln -s ~/newstack

# =============================================================================
# Security audit
# =============================================================================

# Full security audit: dependency vulns + code patterns + secrets
audit:
	@echo "=== govulncheck ==="
	govulncheck ./...
	@echo ""
	@echo "=== gosec ==="
	gosec -quiet -severity=medium ./... || true
	@echo ""
	@echo "=== gitleaks ==="
	gitleaks detect --source . -v 2>/dev/null || echo "gitleaks not installed (go install github.com/gitleaks/gitleaks/v8@latest)"
	@echo ""
	@echo "=== Audit complete ==="

.PHONY: audit

# devci runs this after a green run on main, in a worktree detached at that commit. It tags
# the next patch version without a GitHub release; `dagbump publish` makes the release later.
# The flags are in dagbump's README, "Staged releases".
tag-next:
	go run github.com/panyam/devloop/cmd/dagbump@v0.8.1 release --next-patch --no-github-release --allow-lagging --branch $(LOCAL_CI_BRANCH)
