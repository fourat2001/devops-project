# Projet DevOps - CI/CD avec Docker et Jenkins

## Description
Projet complet de démonstration d'une pipeline CI/CD avec :
- Backend Spring Boot
- Frontend Angular
- Base de données MySQL
- Dockerisation complète
- Pipeline Jenkins automatisé

## Structure du projet
```
devops-project/
├── backend/              # Application Spring Boot
├── frontend/             # Application Angular
├── docker-compose.yml    # Orchestration des conteneurs
└── README.md
```

## Prérequis
- Docker et Docker Compose installés
- Jenkins configuré avec accès Docker
- Compte DockerHub
- SonarQube (pour l'analyse de code)

## Technologies utilisées
- **Backend** : Java 17, Spring Boot 3.x, Maven
- **Frontend** : Angular 17, Node.js
- **Base de données** : MySQL 8
- **CI/CD** : Jenkins, Docker, SonarQube

## Installation et démarrage

### 1. Cloner le projet
```bash
git clone <votre-repo>
cd devops-project
```

### 2. Lancer avec Docker Compose
```bash
docker-compose up -d
```

### 3. Accéder aux services
- **Frontend** : http://localhost:4200
- **Backend API** : http://localhost:8080
- **MySQL** : localhost:3306

## Validation du projet

### Points de validation
1. ✅ Dockerfile backend avec commentaires explicatifs
2. ✅ Dockerfile frontend avec commentaires explicatifs
3. ✅ docker-compose.yml avec depends_on, volumes et networks
4. ✅ Pipeline Jenkins avec tous les stages
5. ✅ Persistance des données MySQL
6. ✅ Communication entre services via network Docker

### Commandes de test
```bash
# Vérifier que les conteneurs tournent
docker ps

# Vérifier les logs
docker-compose logs -f

# Tester la persistance
docker-compose down
docker-compose up -d
# Les données doivent persister

# Vérifier le réseau
docker network ls
docker network inspect devops-project_app-network
```

## Pipeline Jenkins

### Variables d'environnement requises
- `DOCKERHUB_CREDENTIALS` : Credentials Jenkins pour DockerHub
- `SONAR_TOKEN` : Token SonarQube
- `DOCKER_IMAGE_BACKEND` : Nom de l'image backend
- `DOCKER_IMAGE_FRONTEND` : Nom de l'image frontend

### Stages du pipeline
1. **Checkout** : Récupération du code depuis Git
2. **Maven Build** : Compilation et tests du backend
3. **SonarQube Analysis** : Analyse de la qualité du code
4. **Build Docker Image** : Construction de l'image Docker
5. **Push to DockerHub** : Publication sur DockerHub
6. **Docker Compose** : Déploiement des conteneurs

## Auteur
Projet réalisé dans le cadre du cours DevOps
