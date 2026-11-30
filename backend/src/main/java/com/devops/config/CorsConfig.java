package com.devops.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Configuration CORS (Cross-Origin Resource Sharing)
 * Permet au frontend Angular (sur un port différent) d'accéder au backend
 * 
 * @Configuration : indique que cette classe contient des beans Spring
 */
@Configuration
public class CorsConfig {

    /**
     * Configuration globale CORS
     * @Bean : crée un bean Spring géré par le conteneur IoC
     */
    @Bean
    public WebMvcConfigurer corsConfigurer() {
        return new WebMvcConfigurer() {
            @Override
            public void addCorsMappings(CorsRegistry registry) {
                registry.addMapping("/api/**")  // Applique CORS à tous les endpoints /api/*
                        .allowedOrigins(
                                "http://localhost:4200",  // Frontend Angular en développement
                                "http://frontend:80"       // Frontend dans Docker
                        )
                        .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")  // Méthodes HTTP autorisées
                        .allowedHeaders("*")  // Tous les headers autorisés
                        .allowCredentials(true)  // Autorise l'envoi de cookies
                        .maxAge(3600);  // Cache la configuration CORS pendant 1 heure
            }
        };
    }
}
