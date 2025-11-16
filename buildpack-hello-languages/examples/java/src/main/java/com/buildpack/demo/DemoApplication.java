package com.buildpack.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.time.LocalDateTime;

@SpringBootApplication
public class DemoApplication {
    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
        System.out.println("Java server started successfully");
        System.out.println("Buildpack detection: ✅ Java detected");
        System.out.println("Dependencies installed: ✅ Maven packages");
    }
}

@RestController
class HelloController {
    
    @GetMapping("/")
    public String hello() {
        return "{\n" +
               "  \"message\": \"Hello from Java Buildpack Demo!\",\n" +
               "  \"language\": \"Java\",\n" +
               "  \"runtime\": \"JVM\",\n" +
               "  \"version\": \"" + System.getProperty("java.version") + "\",\n" +
               "  \"timestamp\": \"" + LocalDateTime.now() + "\"\n" +
               "}";
    }
    
    @GetMapping("/health")
    public String health() {
        return "{\n" +
               "  \"status\": \"healthy\",\n" +
               "  \"memory\": \"" + Runtime.getRuntime().maxMemory() / 1024 / 1024 + "MB\"\n" +
               "}";
    }
}