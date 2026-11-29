# Exercise — a high-cardinality tag

**Goal:** see that the cost of a tag is not the tag itself, but how many distinct values it takes.

1. In `OrderController`, count requests per user (inject `MeterRegistry` in the constructor):

   ```java
   @GetMapping("/{id}")
   Order get(@PathVariable long id, @RequestParam String userId) {
     Counter.builder("orders.viewed").tag("userId", userId).register(registry).increment();
     return new Order(id, "NEW");
   }
   ```

2. Rebuild and restart ([run.md](../run.md#after-a-code-change)), then send requests from 1,000 different users:

   ```bash
   for i in $(seq 1 5000); do curl -s "localhost:8080/orders/1?userId=u$((RANDOM % 1000))" > /dev/null; done
   ```

3. In Prometheus:
   - `count(orders_viewed_total)` — about 1,000 series for one counter;
   - *Status → TSDB status* — `orders_viewed_total` near the top by series count.

4. Revert the change. On `http.server.requests` the same tag would multiply every URI × status × user.
