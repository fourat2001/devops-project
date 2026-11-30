# 🏗️ Architecture du Projet DevOps

## Vue d'ensemble

```
┌─────────────────────────────────────────────────────────────────┐
│                        DÉVELOPPEUR                               │
│                             │                                     │
│                    git push │                                     │
│                             ▼                                     │
│                    ┌─────────────────┐                           │
│                    │   Git Repository │                           │
│                    └─────────────────┘                           │
│                             │                                     │
│                    webhook  │                                     │
└─────────────────────────────┼─────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      JENKINS CI/CD                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Stage 1: Checkout                                              │
│  ├─ Récupération du code depuis Git                            │
│  └─ Vérification de la branche                                 │
│                                                                  │
│  Stage 2: Maven Build                                           │
│  ├─ mvn clean                                                   │
│  ├─ mvn compile                                                 │
│  ├─ mvn test                                                    │
│  └─ mvn package → backend.jar                                   │
│                                                                  │
│  Stage 3: SonarQube Analysis                                    │
│  ├─ Analyse de la qualité du code                              │
│  ├─ Détection des bugs                                         │
│  ├─ Code smells                                                │
│  └─ Couverture de tests                                        │
│                                                                  │
│  Stage 4: Build Docker Images                                   │
│  ├─ docker build backend/                                       │
│  └─ docker build frontend/                                      │
│                                                                  │
│  Stage 5: Push to DockerHub                                     │
│  ├─ docker login                                                │
│  ├─ docker push backend:tag                                     │
│  ├─ docker push frontend:tag                                    │
│  └─ docker logout                                               │
│                                                                  │
│  Stage 6: Docker Compose Deploy                                 │
│  ├─ docker-compose down                                         │
│  └─ docker-compose up -d                                        │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     ENVIRONNEMENT DOCKER                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Network: app-network (bridge)                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │                                                         │    │
│  │  ┌──────────────────────────────────────────────┐     │    │
│  │  │          SERVICE: MySQL (db)                 │     │    │
│  │  ├──────────────────────────────────────────────┤     │    │
│  │  │  Image: mysql:8.0                            │     │    │
│  │  │  Port: 3306                                  │     │    │
│  │  │  Volume: mysql-data → /var/lib/mysql         │     │    │
│  │  │  Health: mysqladmin ping                     │     │    │
│  │  │  Env:                                        │     │    │
│  │  │    - MYSQL_ROOT_PASSWORD=rootpassword       │     │    │
│  │  │    - MYSQL_DATABASE=devops_db               │     │    │
│  │  └──────────────────────────────────────────────┘     │    │
│  │                       ▲                                │    │
│  │                       │ depends_on                     │    │
│  │                       │ (service_healthy)              │    │
│  │                       │                                │    │
│  │  ┌──────────────────────────────────────────────┐     │    │
│  │  │       SERVICE: Backend (backend)             │     │    │
│  │  ├──────────────────────────────────────────────┤     │    │
│  │  │  Build: ./backend/Dockerfile                 │     │    │
│  │  │  Port: 8080                                  │     │    │
│  │  │  Health: /api/products/health                │     │    │
│  │  │  Env:                                        │     │    │
│  │  │    - DB_HOST=db                             │     │    │
│  │  │    - DB_NAME=devops_db                      │     │    │
│  │  │    - DB_USER=root                           │     │    │
│  │  │    - DB_PASSWORD=rootpassword               │     │    │
│  │  │                                              │     │    │
│  │  │  Stack:                                      │     │    │
│  │  │    ├─ Java 17 JRE                           │     │    │
│  │  │    ├─ Spring Boot 3.2                       │     │    │
│  │  │    └─ backend.jar                           │     │    │
│  │  └──────────────────────────────────────────────┘     │    │
│  │                       ▲                                │    │
│  │                       │ depends_on                     │    │
│  │                       │ (service_healthy)              │    │
│  │                       │                                │    │
│  │  ┌──────────────────────────────────────────────┐     │    │
│  │  │       SERVICE: Frontend (frontend)           │     │    │
│  │  ├──────────────────────────────────────────────┤     │    │
│  │  │  Build: ./frontend/Dockerfile                │     │    │
│  │  │  Port: 4200:80                               │     │    │
│  │  │                                              │     │    │
│  │  │  Stack:                                      │     │    │
│  │  │    ├─ Nginx Alpine                          │     │    │
│  │  │    ├─ Angular 17 (compiled)                 │     │    │
│  │  │    └─ Static files                          │     │    │
│  │  │                                              │     │    │
│  │  │  Nginx Config:                               │     │    │
│  │  │    ├─ Serve static files                    │     │    │
│  │  │    ├─ Proxy /api/* → backend:8080           │     │    │
│  │  │    └─ SPA routing (try_files)               │     │    │
│  │  └──────────────────────────────────────────────┘     │    │
│  │                                                         │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  Volume persistant:                                             │
│  mysql-data (local driver)                                      │
│  └─ Stocke les données MySQL sur l'hôte                        │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        UTILISATEURS                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  http://localhost:4200  ──┐                                     │
│                           │                                     │
│  Frontend Angular    ◄────┘                                     │
│       │                                                          │
│       │ HTTP Requests                                           │
│       │                                                          │
│       └──► http://localhost:4200/api/products                   │
│                 │                                                │
│                 │ Nginx Proxy                                   │
│                 │                                                │
│                 └──► http://backend:8080/api/products           │
│                           │                                     │
│                           │ JDBC                                │
│                           │                                     │
│                           └──► MySQL (db:3306)                  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## 🔄 Flux de données

### 1. Création d'un produit

```
Utilisateur (Navigateur)
    │
    │ POST /api/products
    │ { name, description, price, stock }
    ▼
Frontend (Angular)
    │
    │ ProductService.createProduct()
    │ HttpClient.post()
    ▼
Nginx
    │
    │ Proxy pass /api/* → backend:8080
    ▼
Backend (Spring Boot)
    │
    │ ProductController.createProduct()
    ▼
    │ @Valid validation
    ▼
    │ ProductService.createProduct()
    ▼
    │ ProductRepository.save()
    ▼
    │ JPA/Hibernate
    ▼
MySQL
    │
    │ INSERT INTO products ...
    ▼
    │ Données persistées sur le volume
    ▼
Réponse 201 Created + Product JSON
    │
    ▼
Frontend affiche le succès
```

## 📦 Build des images Docker

### Backend Multi-stage Build

```
┌─────────────────────────────────┐
│   STAGE 1: BUILD                │
├─────────────────────────────────┤
│  Base: maven:3.9.5-temurin-17   │
│  Size: ~500 MB                  │
│                                  │
│  1. COPY pom.xml                │
│  2. RUN mvn dependency:go-offline│
│  3. COPY src/                   │
│  4. RUN mvn clean package       │
│                                  │
│  Output: target/backend.jar     │
└─────────────────────────────────┘
            │
            │ COPY --from=build
            ▼
┌─────────────────────────────────┐
│   STAGE 2: RUNTIME              │
├─────────────────────────────────┤
│  Base: temurin:17-jre-alpine    │
│  Size: ~200 MB                  │
│                                  │
│  1. COPY backend.jar            │
│  2. ENTRYPOINT java -jar ...    │
│                                  │
│  Final Image: ~200 MB           │
│  (60% réduction!)               │
└─────────────────────────────────┘
```

### Frontend Multi-stage Build

```
┌─────────────────────────────────┐
│   STAGE 1: BUILD                │
├─────────────────────────────────┤
│  Base: node:18-alpine           │
│  Size: ~180 MB                  │
│                                  │
│  1. COPY package*.json          │
│  2. RUN npm ci                  │
│  3. COPY src/                   │
│  4. RUN npm run build --prod    │
│                                  │
│  Output: dist/ (static files)   │
└─────────────────────────────────┘
            │
            │ COPY --from=build
            ▼
┌─────────────────────────────────┐
│   STAGE 2: RUNTIME              │
├─────────────────────────────────┤
│  Base: nginx:alpine             │
│  Size: ~30 MB                   │
│                                  │
│  1. COPY dist/ → /usr/share/... │
│  2. COPY nginx.conf             │
│  3. CMD nginx                   │
│                                  │
│  Final Image: ~30 MB            │
│  (83% réduction!)               │
└─────────────────────────────────┘
```

## 🔐 Sécurité

### Flux des credentials

```
Jenkins Credentials Store
    │
    │ credentials('dockerhub-credentials')
    ▼
Environment Variables
    │
    ├─ DOCKERHUB_CREDENTIALS_USR (auto)
    └─ DOCKERHUB_CREDENTIALS_PSW (auto)
         │
         │ Guillemets simples (no interpolation)
         ▼
    Shell Command
         │
         └─ docker login --password-stdin
```

## 🗄️ Persistance des données

### Volume MySQL

```
Host Machine
    │
    └─ /var/lib/docker/volumes/
         │
         └─ devops-project_mysql-data/
              │
              └─ _data/
                   │
                   ├─ ibdata1
                   ├─ mysql/
                   ├─ devops_db/
                   │   ├─ products.ibd
                   │   └─ ...
                   └─ ...
                        ▲
                        │ Mount
                        │
Container MySQL
    │
    └─ /var/lib/mysql/
```

**Comportements** :
- ✅ `docker-compose down` → Données conservées
- ✅ `docker-compose up` → Données restaurées
- ❌ `docker-compose down -v` → Données supprimées

## 🌐 Réseau Docker

### Communication inter-services

```
app-network (bridge)
    │
    ├─ db (172.18.0.2)
    │   └─ Ports: 3306
    │
    ├─ backend (172.18.0.3)
    │   └─ Ports: 8080
    │
    └─ frontend (172.18.0.4)
        └─ Ports: 80

Docker DNS interne:
    db        → 172.18.0.2
    backend   → 172.18.0.3
    frontend  → 172.18.0.4
```

**Avantages** :
- ✅ Isolation réseau
- ✅ Résolution DNS automatique
- ✅ Communication sécurisée
- ✅ Pas d'exposition sur le réseau de l'hôte

## 📊 Healthchecks et démarrage

### Ordre de démarrage avec healthchecks

```
Time  │ Service    │ Status
──────┼────────────┼───────────────────────
 0s   │ db         │ Starting...
      │ backend    │ Waiting (depends_on)
      │ frontend   │ Waiting (depends_on)
──────┼────────────┼───────────────────────
 10s  │ db         │ Starting...
      │            │ healthcheck: attempting...
──────┼────────────┼───────────────────────
 15s  │ db         │ Healthy ✅
      │ backend    │ Starting...
      │ frontend   │ Waiting
──────┼────────────┼───────────────────────
 45s  │ db         │ Healthy ✅
      │ backend    │ Starting...
      │            │ healthcheck: attempting...
──────┼────────────┼───────────────────────
 50s  │ db         │ Healthy ✅
      │ backend    │ Healthy ✅
      │ frontend   │ Starting...
──────┼────────────┼───────────────────────
 60s  │ db         │ Healthy ✅
      │ backend    │ Healthy ✅
      │ frontend   │ Up ✅
──────┴────────────┴───────────────────────
```

## 🎯 Points clés

### Pourquoi cette architecture ?

1. **Séparation des responsabilités**
   - Frontend : UI/UX
   - Backend : Logique métier
   - Database : Persistance

2. **Scalabilité**
   - Chaque service peut être scalé indépendamment
   - Load balancing possible

3. **Maintenance**
   - Chaque service peut être mis à jour séparément
   - Rollback facilité

4. **Sécurité**
   - Isolation réseau
   - Pas d'exposition directe de la DB
   - Credentials sécurisés

5. **Portabilité**
   - Fonctionne partout où Docker fonctionne
   - Dev, staging, prod identiques

---

Cette architecture représente les **best practices** pour une application cloud-native moderne ! 🚀
