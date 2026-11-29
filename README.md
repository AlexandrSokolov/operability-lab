# operability-lab

Hands-on lab for monitoring, observability and diagnostics of Spring Boot services: build it, break it, watch it.

Each case is a fully independent project (own `docker-compose.yml`, `.env`, `infrastructure/`, `services/`) that
shows one way of doing one thing. Cases are meant to be copied into real projects; duplicates between them are
on purpose.

## Cases (in learning order)

- [micrometer-prometheus](micrometer-prometheus/README.md) — Micrometer API + Prometheus registry: metrics pulled by
  Prometheus, shown in Grafana.

## Choosing a tool

- [Metrics instrumentation: Micrometer + Prometheus vs Micrometer + OTLP vs OTel Java agent](docs/metrics-instrumentation-choice.md)
