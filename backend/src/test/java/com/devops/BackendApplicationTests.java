package com.devops;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

/**
 * Test de base pour vérifier que le contexte Spring Boot se charge correctement
 * @SpringBootTest : charge le contexte complet de l'application pour les tests
 */
@SpringBootTest
class BackendApplicationTests {

    /**
     * Test que le contexte Spring se charge sans erreur
     * Ce test vérifie que toutes les dépendances sont correctement configurées
     */
    @Test
    void contextLoads() {
        // Si ce test passe, cela signifie que l'application peut démarrer correctement
    }
}
