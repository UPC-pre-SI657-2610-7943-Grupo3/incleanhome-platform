# InCleanHome Platform
> Orchestration repository for the InCleanHome microservices system.
This repo defines how all InCleanHome components run together in local
development with Docker Compose. It is the **single source of truth** for
the system topology: which services exist, how they connect, which configs
they read, and how to bring them up.

## What this repo contains
| Folder | What it has | Purpose |
|---|---|---|
| `docker-compose.yml` | Service definitions | Orchestrate all containers locally |
| `consul/config-data/` | Per-service JSON configs | Loaded into Consul KV at startup |
| `consul-seeder/` | One-shot loader container | Reads JSONs and PUTs them into Consul |
| `postgres/init-scripts/` | SQL run once at DB creation | PostgreSQL extensions, grants |

## Architecture in one paragraph

**HashiCorp Consul** acts as both Config Server and Service Discovery. A
one-shot **consul-seeder** loads JSON configs into Consul KV at startup. The
**API Gateway (YARP, .NET 9)** is the only externally exposed service; it
routes to the **IAM Service** and **Profile Service** behind it. Each
microservice owns its own **PostgreSQL** database. Service discovery is
**opt-in via environment variable** (`CONSUL_DISCOVERY_ENABLED`) and can be
turned off without code changes.

## Repos in the system

| Repo | What it is |
|---|---|
| **incleanhome-platform** (this) | Orchestration, Consul configs, scripts |
| [`incleanhome-api-gateway`](https://github.com/UPC-pre-SI657-2610-7943-Grupo3/incleanhome-api-gateway) | YARP-based API Gateway in .NET 9 |
| [`incleanhome-iam-service`](https://github.com/UPC-pre-SI657-2610-7943-Grupo3/incleanhome-iam-service) | Identity and Access Management |
| [`incleanhome-profile-service`](https://github.com/UPC-pre-SI657-2610-7943-Grupo3/incleanhome-profile-service) | User profiles |

Future repos (placeholder configs already prepared):
`incleanhome-booking-service`, `incleanhome-payment-service`,
`incleanhome-communication-service`, `incleanhome-reviews-service`,
`incleanhome-search-service`.

## Architecture decisions

### Why Consul instead of a custom Config Server + Discovery Server

The Spring Cloud reference project shown in class implements Config Server
and Discovery Server as bespoke Spring Boot applications. We considered
rebuilding them in .NET and decided against it:

- Off-the-shelf Consul covers both roles in a single component.
- Microsoft provides official client integration (`Microsoft.Extensions.ServiceDiscovery`).
- It saves ~800 lines of code we would otherwise have to write and maintain.
- The local-and-cloud story is identical (same Docker image either way).

Conceptually, Consul fulfills exactly the same architectural roles as
`config-service` + `registry-service` in the reference project. The
defense is: same pattern, more pragmatic implementation.

### Why one PostgreSQL container per microservice
Database-per-service is a foundational pattern in microservices: it
prevents any service from depending on another's schema, and it allows
independent evolution. We use separate containers (not just separate
databases inside one container) to make ownership crystal clear.

## License
For academic use - InCleanHome team.
