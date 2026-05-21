package com.dev_container_demo.demo_application;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;

@RestController
class DemoController {

    @GetMapping("/hello")
    public String hello() {
        return Instant.now().toString();
    }
}
