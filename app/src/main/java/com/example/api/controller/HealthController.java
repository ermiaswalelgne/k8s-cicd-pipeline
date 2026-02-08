package com.example.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.lang.management.ManagementFactory;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class HealthController {

    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> health() {
        long uptime = ManagementFactory.getRuntimeMXBean().getUptime() / 1000;

        return ResponseEntity.ok(Map.of(
                "status", "up",
                "uptime_seconds", uptime,
                "version", System.getenv().getOrDefault("APP_VERSION", "dev")
        ));
    }
}
