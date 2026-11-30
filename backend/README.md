# Backend Spring Boot - DevOps Project

## 📋 Description

API REST Spring Boot pour la gestion de produits. Backend avec base de données MySQL, validation des données et architecture en couches.

## 🏗️ Architecture

```
backend/
├── src/
│   ├── main/
│   │   ├── java/com/devops/
│   │   │   ├── controller/
│   │   │   │   └── ProductController.java    # API REST
│   │   │   ├── service/
│   │   │   │   └── ProductService.java       # Logique métier
│   │   │   ├── repository/
│   │   │   │   └── ProductRepository.java    # Accès données
│   │   │   ├── model/
│   │   │   │   └── Product.java              # Entité JPA
│   │   │   ├── config/
│   │   │   │   └── CorsConfig.java           # Configuration CORS
│   │   │   └── BackendApplication.java       # Classe principale
│   │   └── resources/
│   │       └── application.properties        # Configuration
│   └── test/
│       └── java/com/devops/
│           └── BackendApplicationTests.java  # Tests
├── Dockerfile                                # Multi-stage build
├── pom.xml                                   # Dépendances Maven
└── .dockerignore
```

## 🚀 Installation et démarrage

### Prérequis
- Java 17+
- Maven 3.9+
- MySQL 8.0+

### Configuration de la base de données

Créer une base de données MySQL :

```sql
CREATE DATABASE devops_db;
```

Ou laisser Spring Boot la créer automatiquement (option dans application.properties).

### Configuration

Dans `src/main/resources/application.properties` :

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/devops_db
spring.datasource.username=root
spring.datasource.password=rootpassword
```

### Compilation et démarrage

```bash
# Compilation
mvn clean package

# Exécution
mvn spring-boot:run

# Ou directement le JAR
java -jar target/backend-1.0.0.jar
```

L'application démarre sur http://localhost:8080

## 🐳 Docker

### Construction de l'image

```bash
docker build -t devops-backend .
```

### Exécution du conteneur

```bash
docker run -p 8080:8080 \
  -e DB_HOST=host.docker.internal \
  -e DB_NAME=devops_db \
  -e DB_USER=root \
  -e DB_PASSWORD=rootpassword \
  devops-backend
```

## 📡 API Endpoints

### Health Check
```
GET /api/products/health
```
Vérifie que l'API fonctionne.

### Liste des produits
```
GET /api/products
```
Retourne tous les produits.

### Récupérer un produit
```
GET /api/products/{id}
```
Retourne un produit par son ID.

### Créer un produit
```
POST /api/products
Content-Type: application/json

{
  "name": "Laptop",
  "description": "Ordinateur portable",
  "price": 999.99,
  "stock": 10
}
```

### Mettre à jour un produit
```
PUT /api/products/{id}
Content-Type: application/json

{
  "name": "Laptop Updated",
  "description": "Description mise à jour",
  "price": 899.99,
  "stock": 15
}
```

### Supprimer un produit
```
DELETE /api/products/{id}
```

### Rechercher des produits
```
GET /api/products/search?name=laptop
```

### Produits en rupture de stock
```
GET /api/products/low-stock?threshold=10
```

### Produits par fourchette de prix
```
GET /api/products/price-range?min=100&max=1000
```

## 🧪 Tests

### Exécuter les tests

```bash
mvn test
```

### Avec couverture de code

```bash
mvn clean test jacoco:report
```

## 📊 Analyse SonarQube

```bash
mvn sonar:sonar \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.login=your-token
```

## 📦 Technologies utilisées

- **Spring Boot 3.2** : Framework principal
- **Spring Data JPA** : Accès aux données
- **Spring Web** : API REST
- **MySQL Connector** : Driver MySQL
- **Lombok** : Réduction du code boilerplate
- **Hibernate** : ORM
- **Maven** : Gestion des dépendances

## 🗄️ Modèle de données

### Product

| Champ       | Type         | Description                |
|-------------|--------------|----------------------------|
| id          | Long         | Identifiant unique         |
| name        | String       | Nom du produit (requis)    |
| description | String       | Description (optionnel)    |
| price       | Double       | Prix (requis, positif)     |
| stock       | Integer      | Quantité en stock (requis) |
| createdAt   | LocalDateTime| Date de création           |
| updatedAt   | LocalDateTime| Date de modification       |

## 🔧 Variables d'environnement

| Variable    | Description              | Défaut      |
|-------------|--------------------------|-------------|
| DB_HOST     | Hôte MySQL               | localhost   |
| DB_NAME     | Nom de la base           | devops_db   |
| DB_USER     | Utilisateur MySQL        | root        |
| DB_PASSWORD | Mot de passe MySQL       | rootpassword|

## 📝 Logs

Les logs sont configurés dans `application.properties` :

```properties
logging.level.root=INFO
logging.level.com.devops=DEBUG
logging.level.org.springframework.web=DEBUG
```

## 🔒 Sécurité

- **CORS** : Configuré pour accepter les requêtes depuis le frontend
- **Validation** : Validation des données avec `@Valid`
- **SQL Injection** : Protection via JPA/Hibernate
- **Variables d'environnement** : Pour les informations sensibles

## 🏗️ Architecture en couches

1. **Controller** : Gère les requêtes HTTP et les réponses
2. **Service** : Contient la logique métier
3. **Repository** : Accès aux données (JPA)
4. **Model** : Entités JPA

Cette séparation garantit :
- Meilleure testabilité
- Code maintenable
- Responsabilités bien définies
