# Override if needed: docker build --build-arg JAVA_VERSION=21 .
ARG JAVA_VERSION=25

# Runtime image only: the jar is built on the host (./mvnw package), Docker just runs it.
FROM eclipse-temurin:${JAVA_VERSION}-jre

# Container hardening: never run the app as root.
RUN useradd --system --uid 10001 app
USER app

WORKDIR /app

# Generic: works for any Spring Boot project without changes (exactly one *.jar in target after repackage).
# Override if needed: docker build --build-arg JAR_FILE=path/to/app.jar .
ARG JAR_FILE=target/*.jar
COPY ${JAR_FILE} app.jar


# No EXPOSE on purpose: the port is not part of the image. It comes from the environment (SERVER_PORT),
# and the host port is mapped in docker-compose. A hardcoded EXPOSE would document a value that may be wrong.

# JVM options (memory, remote debugging) come from JAVA_TOOL_OPTIONS in the environment,
# decided by whoever runs the container.
ENTRYPOINT ["java", "-jar", "app.jar"]
