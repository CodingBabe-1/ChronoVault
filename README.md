# ChronoVault — Time-Locked Inheritance Vault on Stellar

[![CI](https://github.com/CodingBabe-1/ChronoVault/actions/workflows/ci.yml/badge.svg)](https://github.com/CodingBabe-1/ChronoVault/actions/workflows/ci.yml)
[![Coverage](https://codecov.io/gh/CodingBabe-1/ChronoVault/branch/main/graph/badge.svg)](https://codecov.io/gh/CodingBabe-1/ChronoVault)
[![OpenAPI Valid](https://github.com/CodingBabe-1/ChronoVault/actions/workflows/ci.yml/badge.svg?label=OpenAPI)](docs/openapi.yaml)

**ChronoVault** is a decentralized "Dead Man's Switch" and digital asset inheritance platform built on **Stellar/Soroban**. Vault owners deposit XLM or whitelisted Stellar tokens and prove liveness through periodic **Passkey (WebAuthn)** check-ins; if check-ins lapse past the configured interval and grace period, funds become releasable to designated beneficiaries without custodians or seed phrases.

---

## Architecture

| Component | Path | Stack | Purpose |
|---|---|---|---|
| **Vault Contract** | [`contracts/ttl_vault`](contracts/ttl_vault) | Rust / Soroban | On-chain vault lifecycle, TTL extensions, Passkey/secp256r1 verification, release rules, hibernation, token allowlist |
| **ZK Verifier** | [`contracts/zk_verifier`](contracts/zk_verifier) | Rust / Soroban | Zero-knowledge verifier stub and integration boundary |
| **Backend API** | [`backend`](backend) | Rust / Axum / SQLite / PostgreSQL / Redis | Check-in reminders (email, SMS, FCM push), 2FA, WebSocket alerts, OpenTelemetry & Prometheus metrics |
| **Web Dashboard** | [`frontend`](frontend) | React / TypeScript / Vite | Vault management UI, countdowns, hibernation controls, Playwright E2E suite |
| **Mobile Apps** | [`mobile`](mobile) | SwiftUI (iOS) & Jetpack Compose (Android) | Native Passkey check-in, push notifications, offline caching, deep links |
| **Operations & Docs** | [`scripts`](scripts), [`docs`](docs) | Bash / OpenAPI 3.1 / Markdown | Testnet/mainnet deployment, DR backup/restore, auth audits, specifications |

---

## Key Capabilities

- **Programmable Inheritance & TTL Mechanics:** Uses Stellar's native state archival and Time-To-Live (TTL) lifecycle to enforce check-in deadlines and automated release eligibility.
- **Passkey Authentication:** WebAuthn (`secp256r1`) signature verification for owner actions (check-ins and withdrawals) without exposing raw seed phrases.
- **Privacy & Beneficiary Controls:** Optional hashed beneficiary commitment (reveal-on-release), conditional acceptance thresholds, multi-beneficiary conflict resolution, and vesting schedules.
- **Safety & Governance:** Vault hibernation windows, withdrawal audit trails, batching, 24-hour dispute windows, contract pause controls, and strict workspace Clippy checks.
- **Multi-Channel Reminders & Observability:** Encrypted email, SMS, and push reminders backed by Redis rate limiting, OpenTelemetry tracing, and Prometheus metrics.

---

## Quick Start

### Prerequisites

- **Rust** `1.70+` with `wasm32-unknown-unknown` target, **Stellar CLI** / **Soroban CLI**
- **Node.js** `18+` (for frontend and commitlint tooling)
- **Docker** `24+` (for the local compose stack) and [`just`](https://just.systems/man/en/packages.html) (optional task runner)

### 1. Configure Environment & Start Local Stack

```bash
cp .env.example .env
docker-compose up -d
```

This starts **PostgreSQL** (`:5432`), **Redis** (`:6379`), **Backend API** (`:3000`), and **Stellar Quickstart** (`:8000`).

### 2. Build, Test & Verify

```bash
# Build Soroban contracts (wasm32 release)
just build          # or ./scripts/build.sh

# Run contract tests and workspace checks
just test           # or ./scripts/test.sh
cargo test          # full workspace test suite
just ci             # build + test + clippy (-D warnings)
```

For frontend development, run `npm install && npm run dev` inside `frontend/`. See [docs/frontend-development.md](docs/frontend-development.md) for environment options and Jest/Playwright test commands.

---

## Smart Contract Entrypoints

Core public entrypoints live in [`contracts/ttl_vault/src/lib.rs`](contracts/ttl_vault/src/lib.rs):

- **Lifecycle & Deposits:** `create_vault`, `deposit`, `withdraw`, `get_vault`, `is_expired`
- **Liveness & Release:** `check_in`, `trigger_release`, `get_release_status`, `update_beneficiary`
- **Hibernation:** `enter_hibernation`, `exit_hibernation`, `get_hibernation`
- **Admin & Asset Controls:** `initialize`, `pause`, `unpause`, `whitelist_token`, `remove_token_whitelist`, `upgrade`

---

## Deployment

Network endpoints and settings are defined in [`environments.toml`](environments.toml) (`standalone`, `futurenet`, `testnet`, `mainnet`).

```bash
# Testnet
stellar keys generate deployer --network testnet
./scripts/deploy_testnet.sh

# Mainnet (requires STELLAR_MAINNET_RPC_URL; prompts for confirmation)
export STELLAR_MAINNET_RPC_URL=https://mainnet.sorobanrpc.com
stellar keys generate deployer-mainnet --network mainnet
./scripts/deploy_mainnet.sh
```

See [docs/deployment-guide.md](docs/deployment-guide.md) and [docs/disaster-recovery-runbook.md](docs/disaster-recovery-runbook.md) for production hardening, rollback, and DR backup/restore workflows.

---

## Documentation

| Topic | Reference |
|---|---|
| System Architecture & TTL Logic | [Architecture](docs/architecture.md) · [TTL Logic](docs/ttl-logic.md) · [ZK Verifier](docs/zk-verifier.md) |
| Security & Threat Model | [Threat Model](docs/threat-model.md) · [Security Controls](docs/security.md) · [Security Policy](SECURITY.md) |
| Backend & API Specs | [OpenAPI 3.1](docs/openapi.yaml) · [Backend API](docs/backend-api.md) · [API Reference](docs/api-reference.md) |
| Vault & Beneficiary Mechanics | [Passkeys](docs/passkeys.md) · [Hibernation](docs/hibernation.md) · [Vesting](docs/vesting-schedules.md) · [Withdrawals](docs/withdrawal-features.md) |
| Clients & Operations | [Frontend Guide](docs/frontend-development.md) · [Mobile Architecture](mobile/README.md) · [Monitoring](docs/monitoring-guide.md) |

---

## Contributing & License

Contributions are welcome — please review [CONTRIBUTING.md](CONTRIBUTING.md) (including Conventional Commits requirements) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) before opening a pull request. Security vulnerabilities should be reported privately per [SECURITY.md](SECURITY.md).

Licensed under the **MIT License**.
