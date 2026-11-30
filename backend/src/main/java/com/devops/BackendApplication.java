package com.devops;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Classe principale de l'application Spring Boot
 * @SpringBootApplication active la configuration automatique, 
 * le scan des composants et la configuration Spring Boot
 */
@SpringBootApplication
public class BackendApplication {

    public static void main(String[] args) {
        SpringApplication.run(BackendApplication.class, args);
        System.out.println("=".repeat(50));
        System.out.println("🚀 Backend Spring Boot démarré avec succès !");
        System.out.println("📊 API accessible sur : http://localhost:8080");
        System.out.println("📝 Documentation : http://localhost:8080/api/products");
        System.out.println("=".repeat(50));
    }
}
