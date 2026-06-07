# Consul Seeder - Loads JSON configs into Consul KV
# This is a one-shot container. It reads /config-data/*.json (mounted as
# volume) and PUTs each file into Consul KV under key `config/<service-name>`.
# After loading, the container exits with code 0.
FROM alpine:3.19

# Install curl and jq (jq for nice logs only)
RUN apk add --no-cache curl jq

# Copy the seeding script
COPY seed.sh /seed.sh
RUN chmod +x /seed.sh

# The CONSUL_HTTP_ADDR env var tells the script where Consul lives.
# Default for compose; can be overridden.
ENV CONSUL_HTTP_ADDR=http://consul:8500

ENTRYPOINT ["/seed.sh"]
