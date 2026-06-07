-- PostgreSQL initialization - shared script for all microservice databases
-- This script runs ONCE when a PostgreSQL container is first created.
-- The database and user are already created by the PostgreSQL entrypoint
-- via POSTGRES_DB and POSTGRES_USER env vars in docker-compose.
-- We only add extensions and grants here.
--
-- Actual tables are created by Entity Framework Core migrations when the
-- corresponding microservice starts.

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

