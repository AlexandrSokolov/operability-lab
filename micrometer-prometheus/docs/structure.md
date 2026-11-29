# Structure — what lies where

```text
micrometer-prometheus/
├── README.md                     links to everything below
├── docker-compose.yml            wires order-service, prometheus, grafana; no values, only ${...} from .env
├── .env                          what this environment decides: image versions, ports, JVM options, memory
├── docs/                         one file per aspect
├── infrastructure/               configs of everything that is not our code
│   ├── compose/
│   │   └── debug.order-service.yml   override: remote debug of order-service on port 5005
│   ├── docker/
│   │   └── http-check.sh             healthcheck for images without curl/wget
│   ├── prometheus/
│   │   └── prometheus.yml            what to scrape: order-service:8080/actuator/prometheus every 15 s
│   └── grafana/provisioning/datasources/
│       └── prometheus.yml            Prometheus as the default data source, created at startup
└── services/
    └── order-service/                independent Spring Boot app (own Maven build)
        ├── Dockerfile                universal, same for every service: runs the jar built on the host
        ├── pom.xml                   webmvc + actuator + micrometer-registry-prometheus
        ├── mvnw, mvnw.cmd, .mvn/     Maven wrapper: no local Maven needed
        └── src/main/
            ├── java/.../OrderController.java     GET /orders/{id}: gives http.server.requests something to count
            └── resources/
                ├── application.yaml              service name + list of settings files
                └── settings/
                    ├── env.yaml                  environment contract: SERVER_PORT, no defaults
                    └── actuator.yaml             which endpoints are open: health, metrics, prometheus
```

**Where the Micrometer + Prometheus link lives:** two dependencies in `pom.xml`, the `prometheus` exposure in
`settings/actuator.yaml`, the scrape job in `infrastructure/prometheus/prometheus.yml`. Everything else is the usual
service and compose setup.
