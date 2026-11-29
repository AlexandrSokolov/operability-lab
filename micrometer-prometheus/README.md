# micrometer-prometheus

A Spring Boot service records metrics with the Micrometer API; the Prometheus registry exposes them at
`/actuator/prometheus`; Prometheus pulls them; Grafana shows them.

Why this option and not another: [choosing metrics instrumentation](../docs/metrics-instrumentation-choice.md).

## Add to a service

**1. `pom.xml`** — two dependencies:

```xml
		<!-- Actuator: health probes and the metrics API (Micrometer comes with it) -->
		<dependency>
			<groupId>org.springframework.boot</groupId>
			<artifactId>spring-boot-starter-actuator</artifactId>
		</dependency>
		<!-- Micrometer -> Prometheus text format at /actuator/prometheus (pull) -->
		<dependency>
			<groupId>io.micrometer</groupId>
			<artifactId>micrometer-registry-prometheus</artifactId>
		</dependency>
```

**2. `src/main/resources/settings/actuator.yaml`** — new file, copy as is:

```yaml
# Actuator: what the runtime sees from outside (health probes for the container, metrics for Prometheus).
management:
  endpoints:
    web:
      exposure:
        # Only what is needed; everything else stays closed (env, heapdump etc. leak secrets).
        include: health, metrics, prometheus
  endpoint:
    health:
      probes:
        # /actuator/health/liveness and /readiness: separate "process alive" from "ready for work".
        # Auto-enabled on Kubernetes only; explicit here for Docker.
        enabled: true
      # Local demo: show components. In production: when-authorized.
      show-details: always
```

**3. `src/main/resources/application.yaml`** — import it:

```yaml
spring:
  config:
    import:
      - classpath:settings/actuator.yaml
```

**4. Check** — change host and port to your service:

```bash
curl -s localhost:8080/actuator/prometheus | head -20
```

## Add Prometheus and Grafana (once per system)

**5. `infrastructure/prometheus/prometheus.yml`** — one job per service:

```yaml
global:
  # How often Prometheus pulls metrics from every target.
  scrape_interval: 15s

scrape_configs:
  - job_name: order-service                  # ← your service name
    metrics_path: /actuator/prometheus
    static_configs:
      # Compose service name + port inside the container.
      - targets: ["order-service:8080"]      # ← your compose service name and container port
```

**6. `infrastructure/grafana/provisioning/datasources/prometheus.yml`** — copy as is:

```yaml
# Provisioning: Grafana creates this data source at startup, no manual setup in the UI.
apiVersion: 1
datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    # Inside the compose network Grafana reaches Prometheus by its service name.
    url: http://prometheus:9090
    isDefault: true
```

**7. `docker-compose.yml`** — two services:

```yaml
  prometheus:
    image: ${PROMETHEUS_IMAGE}
    container_name: prometheus
    depends_on:
      - order-service                        # ← your services
    volumes:
      # Mounted at the image's default config path, so no command override is needed.
      - ./infrastructure/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
    ports:
      - "${PROMETHEUS_HOST_PORT}:9090"

  grafana:
    image: ${GRAFANA_IMAGE}
    container_name: grafana
    depends_on:
      - prometheus
    environment:
      # Local demo only: no login screen, everyone is admin. Never in production.
      GF_AUTH_ANONYMOUS_ENABLED: "true"
      GF_AUTH_ANONYMOUS_ORG_ROLE: Admin
    volumes:
      - ./infrastructure/grafana/provisioning:/etc/grafana/provisioning:ro
    ports:
      - "${GRAFANA_HOST_PORT}:3000"
```

**8. `.env`:**

```dotenv
# Observability
PROMETHEUS_IMAGE=prom/prometheus:v3.13.5
PROMETHEUS_HOST_PORT=9090

GRAFANA_IMAGE=grafana/grafana:13.2.4
GRAFANA_HOST_PORT=3000
```

**9. Check** — every target must be `"up"`:

```bash
curl -s localhost:9090/api/v1/targets | grep -o '"health":"[a-z]*"'
```

## This case

- [Structure — what lies where](docs/structure.md)
- [Run — build, start, stop, clean up](docs/run.md)
- [What to look at](docs/what-to-look-at.md)
- [Dockerfile](docs/dockerfile.md)
- [Debug](docs/debug.md)
- Exercises:
  - [High-cardinality tag](docs/exercises/high-cardinality-tag.md)