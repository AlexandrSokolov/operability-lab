# Dockerfile

`services/order-service/Dockerfile` is **universal**: the same file works for every Spring Boot service, there is no
service name in it. Copy it as is.

- **Runtime image only** (`eclipse-temurin:${JAVA_VERSION}-jre`, default 25). The jar is built on the host
  (`./mvnw package`); Docker only copies `target/*.jar`. So rebuilding the image after a change takes seconds.
- **Not root:** the app runs as the system user `app` (uid 10001).
- **No `EXPOSE`:** the port is not part of the image. It comes from `SERVER_PORT` in the environment; the host port is
  mapped in `docker-compose.yml`.
- **JVM options from outside:** `JAVA_TOOL_OPTIONS` (memory, remote debugging) is set by whoever runs the container —
  here `.env` → `docker-compose.yml`.

Overrides, if ever needed: `docker build --build-arg JAVA_VERSION=21 .`, `--build-arg JAR_FILE=path/to/app.jar`.
