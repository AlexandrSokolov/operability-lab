package com.example.operability.order;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * One endpoint, so that Spring Boot records the http.server.requests metric.
 * No metric code here: the web layer is instrumented by Spring Boot through Micrometer.
 */
@RestController
@RequestMapping("/orders")
class OrderController {

  @GetMapping("/{id}")
  Order get(@PathVariable long id) {
    return new Order(id, "NEW");
  }

  record Order(long id, String status) {
  }
}
