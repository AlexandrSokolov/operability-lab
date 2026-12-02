# Run — build, start, stop, rebuild

All commands from the case folder (`micrometer-prometheus/`).

## Build and start

```bash
# 1. Build the jar on the host (the Dockerfile only copies it)
(cd services/order-service && ./mvnw package)

# 2. Build the image and start everything
docker compose up -d --build
```

Start everything:
```bash
# 2. Build the image and start everything
docker compose up -d --build
```



## Check

```bash
docker compose ps                          # order-service must be "healthy"
curl localhost:8080/orders/42              # {"id":42,"status":"NEW"}
curl localhost:8080/actuator/prometheus    # metrics as plain text
```

UIs: Prometheus <http://localhost:9090>, Grafana <http://localhost:3000>.

## After a code change

```bash
(cd services/order-service && ./mvnw package)
docker compose up -d --build order-service   # rebuilds and recreates only this service
```

## Logs

```bash
docker compose logs -f order-service
```

## Stop

```bash
docker compose down      # stops and removes the containers; no data is kept
```

## Debug

See [debug.md](debug.md).

## Clean up this case

Run from the case folder. Removes this case's containers, networks, volumes and the images built from its
Dockerfiles; pulled images (prometheus, grafana) stay.

```bash
docker compose down --volumes --remove-orphans --rmi local
```

## Clean up everything (all projects)

When it's unclear what runs and from which project (e.g. "container name already in use"). Removes all
containers, unused networks and volumes, and untagged images left by old builds; pulled images stay.

```bash
docker ps -a                       # what runs and from which project (see the names)
docker stop $(docker ps -q)        # stop all running containers
docker container prune -f          # remove all stopped containers
docker network prune -f            # remove unused networks
docker volume prune -af            # remove all unused volumes
docker image prune -f              # remove dangling images (old builds without a tag)
```