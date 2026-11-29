# What to look at

Start the case first ([run.md](run.md)), then send some load:

```bash
while true; do curl -s localhost:8080/orders/$((RANDOM % 100)) > /dev/null; sleep 0.1; done
```

## 1. The raw endpoint — <http://localhost:8080/actuator/prometheus>

Plain text, one line per time series. Find:

- `http_server_requests_seconds_count{...,uri="/orders/{id}"}` — the URI **template**, not `/orders/42`;
- `http_server_requests_seconds_sum` and `..._max` — total and max time of these requests;
- `jvm_memory_used_bytes`, `jvm_threads_live_threads` — JVM metrics you get without any code.

## 2. Prometheus — <http://localhost:9090>

- *Status → Target health*: `order-service` must be **UP**. If not, check the target in `prometheus.yml`.
- Queries (*Query* tab):

  ```promql
  # traffic: requests per second by URI and status
  sum by (uri, status) (rate(http_server_requests_seconds_count[1m]))

  # average latency of GET /orders/{id}
  sum(rate(http_server_requests_seconds_sum{uri="/orders/{id}"}[1m]))
    / sum(rate(http_server_requests_seconds_count{uri="/orders/{id}"}[1m]))

  # how many time series one metric has
  count(http_server_requests_seconds_count)
  ```

  Percentiles (p99) need latency buckets; they are not enabled in this case.

## 3. Grafana — <http://localhost:3000>

*Explore* → data source **Prometheus** (already set up) → paste the same queries → graph view.
