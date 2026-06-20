# InCleanHome Platform

> Orchestration layer for the InCleanHome microservices platform.

This repo does NOT contain application code. It contains:
- The `docker-compose.yml` that wires up Consul + 7 PostgreSQL databases + Gateway + 7 microservices.
- The Consul KV configuration JSONs (one per service) — non-sensitive settings.
- A one-shot seeder that loads those JSONs into Consul on startup.
- PostgreSQL init scripts (extensions).
- Operational scripts (start, stop, reset, log tailing, KV dumping).
- Architecture documentation.

The actual microservices live in their own repos as **siblings of this folder**.

## TL;DR — first run

```bash
cp .env.example .env
# edit .env, set JWT_SIGNING_KEY and other secrets
docker compose up --build -d
```

Then open:
- Consul UI: http://localhost:8500
- API Gateway: http://localhost:8080
- IAM Swagger: http://localhost:5001/swagger
- ... etc. (see `docs/how-to-run.md`)

## Repos consumed by this platform

| Repo | What it is |
|---|---|
| `incleanhome-platform/` | This repo |
| `incleanhome-api-gateway/` | YARP reverse proxy |
| `incleanhome-iam-service/` | Identity & Access Management |
| `incleanhome-profile-service/` | Client + worker profiles |
| `incleanhome-booking-service/` | Booking requests |
| `incleanhome-payment-service/` | Payments + MercadoPago |
| `incleanhome-communication-service/` | Messaging (Twilio) + Notifications (FCM + in-app) |
| `incleanhome-reviews-service/` | Reviews + Reports + Suspension appeals |
| `incleanhome-search-service/` | Worker discovery + availability |

All these MUST be cloned/extracted as **sibling folders** to this one.

## Folder structure

```
incleanhome-platform/
├── README.md                                  (this file)
├── .env.example                               (copy to .env)
├── docker-compose.yml                         (orchestration)
├── consul/
│   ├── consul-config.json                     (consul agent config)
│   └── config-data/                           (one JSON per service)
│       ├── api-gateway.json
│       ├── iam-service.json
│       ├── profile-service.json
│       ├── booking-service.json
│       ├── payment-service.json
│       ├── communication-service.json
│       ├── reviews-service.json
│       └── search-service.json
├── consul-seeder/                             (one-shot KV seeder)
├── postgres/init-scripts/                     (extensions: uuid-ossp, pgcrypto)
├── scripts/                                   (start/stop/reset/logs/kv-dump)
└── docs/
    ├── architecture.md
    ├── how-to-run.md
    ├── env-vars-reference.md
    ├── adding-a-service.md
    └── event-catalog.md
```

## Architecture summary

- **API Gateway** (YARP) at port 8080 — single entry point for the frontend.
- **Consul** at port 8500 — config server (KV) + service discovery.
- **CloudAMQP** (external) — RabbitMQ as a service for inter-service events.
- **Database-per-service** — every microservice owns its own PostgreSQL DB.
- **JWT (HS256)** — issued by IAM, validated by gateway AND by every microservice.

See `docs/architecture.md` for the full picture, including the event map and
external dependencies (Auth0, MercadoPago, Twilio, Firebase).
