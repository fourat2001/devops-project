# Guide de Validation du Projet DevOps

## 📋 Table des matières
1. [Prérequis](#prérequis)
2. [Installation de Docker](#installation-de-docker)
3. [Configuration Jenkins](#configuration-jenkins)
4. [Explication des Dockerfiles](#explication-des-dockerfiles)
5. [Explication du docker-compose.yml](#explication-du-docker-composeyml)
6. [Explication du Pipeline Jenkins](#explication-du-pipeline-jenkins)
7. [Tests de Validation](#tests-de-validation)

---

## 🔧 Prérequis

### 1. Projet complet ✅
- ✅ Backend Spring Boot avec API REST
- ✅ Frontend Angular
- ✅ Base de données MySQL
- ✅ Code déposé sur Git

### 2. Pipeline CI existant ✅
- ✅ Stage Checkout
- ✅ Stage Maven Build
- ✅ Stage SonarQube Analysis

---

## 🐳 Installation de Docker

### Sur Ubuntu (où Jenkins est installé)

```bash
# 1. Mettre à jour les paquets
sudo apt-get update

# 2. Installer les dépendances
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# 3. Ajouter la clé GPG officielle de Docker
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# 4. Configurer le dépôt Docker
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 5. Installer Docker Engine et Docker Compose
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# 6. Vérifier l'installation
docker --version
docker compose version
```

### Configuration des permissions pour Jenkins

```bash
# TRÈS IMPORTANT : Ajouter l'utilisateur jenkins au groupe docker
sudo usermod -aG docker jenkins

# Redémarrer Jenkins pour appliquer les changements
sudo systemctl restart jenkins

# Vérifier que Jenkins peut exécuter Docker
sudo -u jenkins docker ps
```

**⚠️ ATTENTION** : Sans cette étape, Jenkins ne pourra pas exécuter de commandes Docker et vous obtiendrez l'erreur `permission denied on docker socket`.

---

## ⚙️ Configuration Jenkins

### 1. Créer les Credentials DockerHub

1. Aller dans **Manage Jenkins** > **Credentials**
2. Cliquer sur **(global)** > **Add Credentials**
3. Configurer :
   - **Kind** : Username with password
   - **Username** : votre username DockerHub
   - **Password** : votre mot de passe DockerHub
   - **ID** : `dockerhub-credentials`
   - **Description** : DockerHub Credentials
4. Sauvegarder

### 2. Créer le Credential SonarQube

1. Dans **Credentials**, cliquer sur **Add Credentials**
2. Configurer :
   - **Kind** : Secret text
   - **Secret** : votre token SonarQube
   - **ID** : `sonarqube-token`
   - **Description** : SonarQube Token
3. Sauvegarder

### 3. Créer le projet Pipeline

1. Cliquer sur **New Item**
2. Nom : `DevOps-Pipeline`
3. Type : **Pipeline**
4. Dans **Pipeline** :
   - **Definition** : Pipeline script from SCM
   - **SCM** : Git
   - **Repository URL** : votre repo Git
   - **Script Path** : `Jenkinsfile`
5. Sauvegarder

---

## 📝 Explication des Dockerfiles

### Dockerfile Backend (Multi-stage Build)

```dockerfile
# ÉTAPE 1 : BUILD
FROM maven:3.9.5-eclipse-temurin-17 AS build
```
**Explication** : 
- Utilise une image Maven avec Java 17 pour compiler le projet
- `AS build` : nomme cette étape pour la référencer plus tard
- **Pourquoi Maven** : Maven contient tous les outils nécessaires pour compiler un projet Java

```dockerfile
WORKDIR /app
```
**Explication** :
- Définit le répertoire de travail dans le conteneur
- Toutes les commandes suivantes s'exécutent dans `/app`

```dockerfile
COPY pom.xml .
RUN mvn dependency:go-offline -B
```
**Explication** :
- **Optimisation Docker** : Copie d'abord uniquement `pom.xml`
- Télécharge toutes les dépendances Maven
- **Avantage** : Si le code change mais pas `pom.xml`, Docker réutilise le cache
- `-B` : mode batch (non-interactif)

```dockerfile
COPY src ./src
RUN mvn clean package -DskipTests
```
**Explication** :
- Copie le code source après les dépendances (optimisation du cache)
- `mvn clean package` : compile et crée le fichier JAR
- `-DskipTests` : saute les tests (déjà exécutés dans Jenkins)

```dockerfile
# ÉTAPE 2 : RUNTIME
FROM eclipse-temurin:17-jre-alpine
```
**Explication** :
- Utilise une image légère avec seulement le Java Runtime (pas le JDK complet)
- `alpine` : distribution Linux minimale (~5MB)
- **Résultat** : Image finale beaucoup plus petite (~200MB vs ~500MB)

```dockerfile
COPY --from=build /app/target/*.jar app.jar
```
**Explication** :
- Copie uniquement le JAR construit depuis l'étape BUILD
- `--from=build` : référence l'étape précédente
- **Avantage** : L'image finale ne contient pas Maven ni le code source

```dockerfile
EXPOSE 8080
```
**Explication** :
- Documente que l'application écoute sur le port 8080
- **Important** : Cette instruction est documentaire, le port doit être publié avec `-p` ou dans `docker-compose.yml`

```dockerfile
ENTRYPOINT ["java", "-jar", "app.jar"]
```
**Explication** :
- Commande de démarrage de l'application
- `ENTRYPOINT` : commande principale non modifiable (contrairement à `CMD`)
- Lance le fichier JAR avec Java

---

### Dockerfile Frontend (Multi-stage Build)

```dockerfile
# ÉTAPE 1 : BUILD
FROM node:18-alpine AS build
```
**Explication** :
- Utilise Node.js 18 pour compiler l'application Angular
- `alpine` : version légère de l'image

```dockerfile
COPY package*.json ./
RUN npm ci
```
**Explication** :
- Copie d'abord les fichiers de dépendances (optimisation cache)
- `npm ci` : installation clean (plus rapide et déterministe que `npm install`)
- Utilise `package-lock.json` pour garantir les mêmes versions

```dockerfile
COPY . .
RUN npm run build -- --configuration production
```
**Explication** :
- Copie tout le code source
- Compile Angular en mode production :
  - Minification du code
  - AOT (Ahead-of-Time) compilation
  - Tree-shaking (suppression du code inutilisé)
  - Optimisation des bundles

```dockerfile
# ÉTAPE 2 : RUNTIME
FROM nginx:alpine
```
**Explication** :
- Utilise Nginx pour servir les fichiers statiques
- `nginx:alpine` : image très légère (~23MB)
- **Pourquoi Nginx** : Serveur web haute performance pour fichiers statiques

```dockerfile
COPY --from=build /app/dist/devops-frontend /usr/share/nginx/html
```
**Explication** :
- Copie les fichiers compilés depuis l'étape BUILD
- `/usr/share/nginx/html` : répertoire par défaut de Nginx
- **Résultat** : Image finale très légère (~30MB)

```dockerfile
COPY nginx.conf /etc/nginx/nginx.conf
```
**Explication** :
- Copie la configuration personnalisée de Nginx
- Nécessaire pour gérer correctement le routage Angular (SPA)

```dockerfile
CMD ["nginx", "-g", "daemon off;"]
```
**Explication** :
- Démarre Nginx en mode foreground
- `daemon off` : **CRUCIAL** pour Docker, sinon le conteneur s'arrête immédiatement

---

## 🐋 Explication du docker-compose.yml

### Structure globale

```yaml
version: '3.8'
```
**Explication** : Version de la syntaxe Docker Compose (3.8 est stable et moderne)

---

### Service 1 : Base de données (db)

```yaml
db:
  image: mysql:8.0
  container_name: devops-db
  restart: always
```
**Explication** :
- `image` : Utilise l'image officielle MySQL version 8.0
- `container_name` : Nom fixe pour faciliter l'identification
- `restart: always` : Redémarre automatiquement le conteneur en cas d'arrêt

```yaml
environment:
  MYSQL_ROOT_PASSWORD: rootpassword
  MYSQL_DATABASE: devops_db
```
**Explication** :
- Variables d'environnement pour configurer MySQL au premier démarrage
- `MYSQL_DATABASE` : crée automatiquement la base de données

```yaml
volumes:
  - mysql-data:/var/lib/mysql
```
**Explication** :
- **VOLUME PERSISTANT** : Les données MySQL sont stockées dans un volume Docker nommé
- `/var/lib/mysql` : répertoire par défaut des données MySQL
- **AVANTAGE** : Les données survivent à `docker-compose down`
- **TEST** : Pour vérifier la persistance, arrêtez et relancez les conteneurs

```yaml
networks:
  - app-network
```
**Explication** :
- Connecte le service au réseau personnalisé `app-network`
- Permet la communication entre services par nom (db, backend, frontend)

```yaml
healthcheck:
  test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-prootpassword"]
  interval: 10s
  timeout: 5s
  retries: 5
```
**Explication** :
- Vérifie que MySQL est prêt à accepter des connexions
- `interval` : vérifie toutes les 10 secondes
- `retries` : 5 tentatives avant de considérer le service comme "unhealthy"
- **IMPORTANT** : Utilisé par `depends_on` pour attendre que MySQL soit vraiment prêt

---

### Service 2 : Backend

```yaml
backend:
  build:
    context: ./backend
    dockerfile: Dockerfile
```
**Explication** :
- Construit l'image à partir du Dockerfile local
- `context` : répertoire contenant le code source
- **Différence avec `image`** : `build` compile localement, `image` télécharge depuis Docker Hub

```yaml
depends_on:
  db:
    condition: service_healthy
```
**Explication** :
- **CONTRAINTE IMPORTANTE** : Le backend attend que la DB soit "healthy"
- `condition: service_healthy` : attend que le healthcheck de db réussisse
- **Sans cette contrainte** : Le backend démarrerait avant MySQL et crasherait

```yaml
environment:
  DB_HOST: db
  DB_NAME: devops_db
```
**Explication** :
- `DB_HOST: db` : **NOM DU SERVICE** utilisé comme hostname
- Docker résout automatiquement "db" vers l'IP du conteneur MySQL
- Ces variables sont utilisées dans `application.properties`

---

### Service 3 : Frontend

```yaml
frontend:
  build:
    context: ./frontend
    dockerfile: Dockerfile
  ports:
    - "4200:80"
```
**Explication** :
- Construit l'image frontend
- `4200:80` : Mappe le port 80 du conteneur (Nginx) vers le port 4200 de l'hôte
- **Accès** : http://localhost:4200

```yaml
depends_on:
  backend:
    condition: service_healthy
```
**Explication** :
- Le frontend attend que le backend soit "healthy"
- **Ordre de démarrage** : db → backend → frontend

---

### Volumes et Networks

```yaml
volumes:
  mysql-data:
    driver: local
```
**Explication** :
- Déclare le volume nommé pour la persistance
- `driver: local` : stocke les données localement sur l'hôte
- **Emplacement** : `/var/lib/docker/volumes/` (géré par Docker)

```yaml
networks:
  app-network:
    driver: bridge
```
**Explication** :
- Crée un réseau Docker isolé pour l'application
- `bridge` : type de réseau par défaut, permet la communication entre conteneurs
- **Sécurité** : Les services ne sont pas exposés sur le réseau de l'hôte

---

## 🔄 Explication du Pipeline Jenkins

### Variables d'environnement

```groovy
environment {
    DOCKER_IMAGE_BACKEND = 'votre-username/devops-backend'
    IMAGE_TAG = "${BUILD_NUMBER}"
    DOCKERHUB_CREDENTIALS = credentials('dockerhub-credentials')
}
```
**Explication** :
- **Évite les répétitions** : Définit les noms d'images une seule fois
- `${BUILD_NUMBER}` : Variable Jenkins, s'incrémente à chaque build
- `credentials()` : Fonction Jenkins pour récupérer les credentials stockés

---

### Stage 1 : Checkout

```groovy
stage('Checkout') {
    steps {
        checkout scm
    }
}
```
**Explication** :
- `checkout scm` : Récupère le code depuis le repo Git configuré
- `scm` : Source Code Management (Git, SVN, etc.)
- Jenkins configure automatiquement cette étape

---

### Stage 2 : Maven Build

```groovy
stage('Maven Build') {
    steps {
        dir('backend') {
            sh 'mvn clean package'
        }
    }
}
```
**Explication** :
- `dir('backend')` : Change temporairement le répertoire de travail
- `sh` : Exécute une commande shell
- `mvn clean package` : Compile et crée le JAR
- **Résultat** : Fichier JAR dans `backend/target/`

---

### Stage 3 : SonarQube Analysis

```groovy
sh '''
    mvn sonar:sonar \
    -Dsonar.host.url=${SONAR_HOST_URL} \
    -Dsonar.login=${SONAR_TOKEN}
'''
```
**Explication** :
- `sonar:sonar` : Plugin Maven pour SonarQube
- `-Dsonar.host.url` : URL du serveur SonarQube
- `-Dsonar.login` : Token d'authentification
- **IMPORTANT** : Guillemets simples `'''` pour éviter l'interpolation par Groovy

---

### Stage 4 : Build Docker Image

```groovy
sh "docker build -t ${DOCKER_IMAGE_BACKEND}:${IMAGE_TAG} ."
sh "docker tag ${DOCKER_IMAGE_BACKEND}:${IMAGE_TAG} ${DOCKER_IMAGE_BACKEND}:latest"
```
**Explication** :
- Première commande : Construit l'image avec un tag versionné (ex: build-123)
- Deuxième commande : Tag l'image comme "latest"
- **Avantage** : Permet de garder un historique des versions

---

### Stage 5 : Push to DockerHub

```groovy
sh 'echo $DOCKERHUB_CREDENTIALS_PSW | docker login -u $DOCKERHUB_CREDENTIALS_USR --password-stdin'
sh "docker push ${DOCKER_IMAGE_BACKEND}:${IMAGE_TAG}"
sh 'docker logout'
```
**Explication** :
- Login à DockerHub avec les credentials Jenkins
- `$DOCKERHUB_CREDENTIALS_USR` : Username (auto-créé par Jenkins)
- `$DOCKERHUB_CREDENTIALS_PSW` : Password (auto-créé par Jenkins)
- `--password-stdin` : Lecture sécurisée du mot de passe
- **SÉCURITÉ** : Toujours se déconnecter après le push

---

### Stage 6 : Docker Compose

```groovy
sh 'docker-compose down || true'
sh 'docker-compose up -d --build'
```
**Explication** :
- `down` : Arrête et supprime les anciens conteneurs
- `|| true` : Continue même si la commande échoue (si aucun conteneur n'existe)
- `-d` : Mode détaché (arrière-plan)
- `--build` : Reconstruit les images si nécessaire

---

## ✅ Tests de Validation

### Test 1 : Docker est correctement installé

```bash
# Vérifier les versions
docker --version
docker compose version

# Vérifier que Jenkins peut exécuter Docker
sudo -u jenkins docker ps
```

**Résultat attendu** :
```
Docker version 24.0.x
Docker Compose version 2.x.x
(Liste des conteneurs, même vide)
```

---

### Test 2 : Construction des images en local

```bash
# Backend
cd backend
docker build -t test-backend .

# Frontend
cd ../frontend
docker build -t test-frontend .
```

**Résultat attendu** : Les deux images se construisent sans erreur

---

### Test 3 : Test de Docker Compose

```bash
# Lancer tous les services
docker-compose up -d

# Vérifier que les conteneurs tournent
docker-compose ps

# Vérifier les logs
docker-compose logs -f
```

**Résultat attendu** :
```
NAME                  STATUS
devops-db             Up (healthy)
devops-backend        Up (healthy)
devops-frontend       Up
```

---

### Test 4 : Accès aux services

1. **Frontend** : Ouvrir http://localhost:4200
   - ✅ La page Angular s'affiche

2. **Backend API** : Ouvrir http://localhost:8080/api/products
   - ✅ Renvoie une liste JSON (vide ou avec données)

3. **Health Check Backend** : http://localhost:8080/api/products/health
   - ✅ Renvoie "Backend API is running! ✅"

---

### Test 5 : Persistance des données

```bash
# Créer un produit via le frontend
# (utiliser le formulaire)

# Arrêter les conteneurs
docker-compose down

# Redémarrer les conteneurs
docker-compose up -d

# Vérifier que les données sont toujours là
# Recharger http://localhost:4200
```

**Résultat attendu** : Les produits créés sont toujours présents

---

### Test 6 : Communication entre services

```bash
# Entrer dans le conteneur backend
docker exec -it devops-backend sh

# Ping la base de données
ping db

# Sortir
exit
```

**Résultat attendu** : Le ping vers "db" fonctionne (résolution DNS)

---

### Test 7 : Pipeline Jenkins

1. Pusher le code sur Git
2. Dans Jenkins, cliquer sur "Build Now"
3. Observer les stages qui passent au vert :
   - ✅ Checkout
   - ✅ Maven Build
   - ✅ SonarQube Analysis
   - ✅ Build Docker Image Backend
   - ✅ Build Docker Image Frontend
   - ✅ Push to DockerHub
   - ✅ Docker Compose Deploy

---

## 📚 Points clés pour la validation

### Questions attendues

**Q1 : Pourquoi utiliser un multi-stage build ?**
- Réduit la taille de l'image finale
- Sépare l'environnement de build et de runtime
- Améliore la sécurité (pas d'outils de build dans l'image finale)

**Q2 : Pourquoi `depends_on` avec `condition: service_healthy` ?**
- Garantit l'ordre de démarrage
- Attend que MySQL soit vraiment prêt (pas juste démarré)
- Évite les erreurs de connexion au démarrage

**Q3 : Comment fonctionne la persistance des volumes ?**
- Les données sont stockées dans un volume Docker nommé
- Le volume survit à `docker-compose down`
- Seul `docker-compose down -v` supprime les volumes

**Q4 : Pourquoi utiliser guillemets simples dans le Jenkinsfile ?**
- Évite l'interpolation des variables par Groovy
- Protège les secrets (credentials)
- Les variables sont interprétées par le shell, pas par Groovy

**Q5 : Comment les services communiquent-ils ?**
- Via le réseau Docker `app-network`
- Docker résout les noms de services en IP (DNS interne)
- Ex: "db" est résolu vers l'IP du conteneur MySQL

---

## 🎯 Checklist finale

- [ ] Docker et Docker Compose installés
- [ ] Utilisateur jenkins ajouté au groupe docker
- [ ] Jenkins redémarré
- [ ] Credentials DockerHub créés dans Jenkins
- [ ] Token SonarQube créé dans Jenkins
- [ ] Dockerfile backend commenté et fonctionnel
- [ ] Dockerfile frontend commenté et fonctionnel
- [ ] docker-compose.yml avec depends_on, volumes, networks
- [ ] Pipeline Jenkins avec tous les stages
- [ ] Test local réussi : `docker-compose up -d`
- [ ] Test de persistance réussi
- [ ] Pipeline Jenkins exécuté avec succès

---

## 🚀 Bonne chance pour la validation !

N'oubliez pas : **La compréhension du code est plus importante que le code lui-même.**

Soyez capable d'expliquer chaque ligne et chaque choix technique !
