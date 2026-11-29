# Metrics instrumentation — which option

How a Spring Boot service gets its metrics out. Each option is (or will be) a case in this repo.

## Micrometer API + Prometheus registry — [case](../micrometer-prometheus/README.md)

The code and libraries write to Micrometer; the Prometheus registry exposes `/actuator/prometheus` as plain text;
Prometheus **pulls** it.

- **Good:** built into Spring Boot (two dependencies); no extra component between the app and Prometheus; the text
  format is a de-facto standard read by many tools (Prometheus, VictoriaMetrics, Grafana Alloy, OTel Collector).
- **You don't get:** traces and logs — this is metrics only; Prometheus must be able to reach every instance.

## Micrometer API + OTLP registry — case planned

The code still writes to Micrometer; the OTLP registry **pushes** metrics to an OTel Collector (or any backend that
accepts OTLP). Spring Boot 4: `spring-boot-starter-opentelemetry`.

- **Good:** same code as above; one protocol (OTLP) for metrics, traces and logs; the Collector decides where data goes.
- **You don't get:** simplicity — one more component (Collector) to run and configure.

## OTel Java agent, no Micrometer — case planned

Attached at JVM start (`-javaagent`); it changes the bytecode of known libraries (Spring MVC, JDBC, Kafka) to record
metrics and traces.

- **Good:** no code changes; the same approach for services in other languages.
- **You don't get:** your own business metrics without code; a change in the delivery (agent jar in the image, JVM
  flag); sensitivity to agent and library versions.
