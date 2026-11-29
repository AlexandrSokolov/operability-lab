# Debug

Remote debugging of a service running in Docker. The JDWP agent is added by an override file, never by the base
`docker-compose.yml`: it gives full control over the JVM and must not reach production.

**One override file per service, always port 5005:** `infrastructure/compose/debug.<service>.yml`. One IntelliJ
config fits every service; which service is debugged is chosen by the file name. One service at a time.

Start with debugging:
```bash
docker compose -f docker-compose.yml -f infrastructure/compose/debug.order-service.yml up -d
```

Check the agent is listening (expect "Listening for transport dt_socket at address: 5005"):
```bash
docker compose logs order-service | grep -E "JAVA_TOOL_OPTIONS|dt_socket"
```

Back to normal (recreates the container without the agent):
```bash
docker compose up -d
```

IntelliJ: *Run → Edit Configurations → + → Remote JVM Debug*, host `localhost`, port `5005`.

**How the override merges:** `environment` values replace the base ones, so if the base `JAVA_TOOL_OPTIONS` ever gets
its own options, repeat them here. `ports` lists are merged, so 5005 is added to the normal port.

**A new service:** copy the file, rename it to `debug.<service>.yml`, change the service name and the 
`*_JAVA_OPTS` variable.
