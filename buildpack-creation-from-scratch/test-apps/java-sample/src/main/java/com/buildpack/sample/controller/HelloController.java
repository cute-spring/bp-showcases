package com.buildpack.sample.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@RestController
public class HelloController {

    @GetMapping("/")
    public Map<String, Object> hello() {
        Map<String, Object> response = new HashMap<>();
        response.put("message", "Hello from Java Buildpack Sample!");
        response.put("timestamp", LocalDateTime.now().toString());
        response.put("java_version", System.getProperty("java.version"));
        response.put("environment", System.getenv().getOrDefault("SPRING_PROFILES_ACTIVE", "development"));
        response.put("endpoints", new String[]{
            "/health",
            "/info", 
            "/env"
        });
        return response;
    }

    @GetMapping("/health")
    public Map<String, Object> health() {
        Map<String, Object> response = new HashMap<>();
        response.put("status", "healthy");
        response.put("timestamp", LocalDateTime.now().toString());
        return response;
    }

    @GetMapping("/info")
    public Map<String, Object> info() {
        Map<String, Object> response = new HashMap<>();
        response.put("app", "Java Sample Application");
        response.put("version", "1.0.0");
        response.put("description", "A sample application for testing Buildpacks");
        response.put("built_with", new String[]{"Java", "Spring Boot", "Maven"});
        response.put("features", new String[]{
            "REST API", 
            "Health checks", 
            "Environment info"
        });
        return response;
    }

    @GetMapping("/env")
    public Map<String, Object> env() {
        Map<String, Object> response = new HashMap<>();
        Map<String, String> envVars = new HashMap<>();
        
        // 安全的环境变量
        String[] safeEnvVars = {
            "SPRING_PROFILES_ACTIVE", "SERVER_PORT", "HOSTNAME",
            "PATH", "HOME", "PWD", "LANG", "JAVA_HOME"
        };
        
        for (String key : safeEnvVars) {
            String value = System.getenv(key);
            if (value != null) {
                envVars.put(key, value);
            }
        }
        
        response.put("environment_variables", envVars);
        response.put("total_count", envVars.size());
        return response;
    }
}