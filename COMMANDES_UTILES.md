# 📝 Commandes Utiles - Projet DevOps

## 🐳 Docker

### Installation et vérification

```bash
# Vérifier la version de Docker
docker --version

# Vérifier la version de Docker Compose
docker compose version

# Vérifier que Docker fonctionne
docker ps

# Informations système Docker
docker info

# Vérifier que l'utilisateur jenkins peut utiliser Docker
sudo -u jenkins docker ps
```

### Gestion des images

```bash
# Lister les images Docker
docker images

# Supprimer une image
docker rmi <image_name>

# Supprimer toutes les images non utilisées
docker image prune -a

# Construire une image manuellement
docker build -t <nom_image>:<tag> .

# Tag une image
docker tag <source_image> <target_image>

# Inspecter une image
docker inspect <image_name>
```

### Gestion des conteneurs

```bash
# Lister les conteneurs actifs
docker ps

# Lister tous les conteneurs (actifs et arrêtés)
docker ps -a

# Arrêter un conteneur
docker stop <container_id>

# Démarrer un conteneur
docker start <container_id>

# Redémarrer un conteneur
docker restart <container_id>

# Supprimer un conteneur
docker rm <container_id>

# Supprimer tous les conteneurs arrêtés
docker container prune

# Voir les logs d'un conteneur
docker logs <container_name>
docker logs -f <container_name>  # Mode suivi

# Entrer dans un conteneur
docker exec -it <container_name> sh
docker exec -it <container_name> bash

# Voir les statistiques des conteneurs
docker stats
```

### DockerHub

```bash
# Se connecter à DockerHub
docker login

# Pousser une image
docker push <username>/<image_name>:<tag>

# Télécharger une image
docker pull <image_name>:<tag>

# Se déconnecter
docker logout
```

---

## 🐋 Docker Compose

### Gestion des services

```bash
# Démarrer tous les services
docker-compose up

# Démarrer en mode détaché (arrière-plan)
docker-compose up -d

# Démarrer et reconstruire les images
docker-compose up -d --build

# Arrêter les services
docker-compose stop

# Arrêter et supprimer les conteneurs
docker-compose down

# Arrêter et supprimer les conteneurs + volumes
docker-compose down -v

# Arrêter et supprimer tout (conteneurs, volumes, images)
docker-compose down -v --rmi all

# Redémarrer les services
docker-compose restart
```

### Monitoring et logs

```bash
# Voir l'état des services
docker-compose ps

# Voir les logs de tous les services
docker-compose logs

# Voir les logs en temps réel
docker-compose logs -f

# Voir les logs d'un service spécifique
docker-compose logs backend
docker-compose logs -f backend

# Voir les dernières N lignes
docker-compose logs --tail=100

# Voir les statistiques
docker-compose stats
```

### Gestion individuelle des services

```bash
# Redémarrer un service spécifique
docker-compose restart backend

# Reconstruire un service spécifique
docker-compose build backend

# Redémarrer avec reconstruction
docker-compose up -d --build backend

# Arrêter un service spécifique
docker-compose stop frontend

# Voir les logs d'un service
docker-compose logs -f db
```

### Nettoyage

```bash
# Supprimer les conteneurs, réseaux et volumes orphelins
docker-compose down --remove-orphans

# Nettoyer tout le système Docker
docker system prune -a

# Nettoyer seulement les volumes
docker volume prune

# Nettoyer seulement les réseaux
docker network prune
```

---

## 📊 Vérification et Debugging

### Vérifier que tout fonctionne

```bash
# 1. Vérifier que les conteneurs tournent
docker-compose ps

# Résultat attendu :
# devops-db        Up (healthy)
# devops-backend   Up (healthy)
# devops-frontend  Up

# 2. Vérifier les logs
docker-compose logs backend | grep "Started BackendApplication"

# 3. Tester le backend
curl http://localhost:8080/api/products/health

# 4. Tester la connexion à MySQL depuis le backend
docker exec -it devops-backend sh
ping db
exit
```

### Debugging des problèmes

```bash
# Problème : Backend ne démarre pas
docker-compose logs backend

# Problème : Connexion MySQL refusée
docker-compose logs db
docker exec -it devops-db mysql -u root -p

# Problème : Frontend ne charge pas
docker-compose logs frontend
curl http://localhost:4200

# Problème : Réseau Docker
docker network ls
docker network inspect devops-project_app-network

# Problème : Volumes
docker volume ls
docker volume inspect devops-project_mysql-data
```

---

## 🔧 Maven (Backend)

```bash
cd backend

# Nettoyer et compiler
mvn clean compile

# Compiler et exécuter les tests
mvn clean test

# Créer le fichier JAR
mvn clean package

# Sauter les tests
mvn clean package -DskipTests

# Exécuter l'application localement
mvn spring-boot:run

# Analyse SonarQube
mvn sonar:sonar \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.login=<votre_token>
```

---

## 📦 NPM (Frontend)

```bash
cd frontend

# Installer les dépendances
npm install

# Démarrer le serveur de développement
npm start

# Compiler pour la production
npm run build

# Compiler avec configuration spécifique
npm run build -- --configuration production

# Exécuter les tests
npm test

# Vérifier les versions des packages
npm outdated

# Mettre à jour les packages
npm update
```

---

## 🔄 Git

```bash
# Initialiser le repo (si pas déjà fait)
git init

# Ajouter tous les fichiers
git add .

# Commit
git commit -m "Initial commit - Projet DevOps complet"

# Lier au repo distant
git remote add origin <url_repo>

# Pousser sur le repo
git push -u origin main

# Vérifier le statut
git status

# Voir l'historique
git log --oneline

# Créer une branche
git checkout -b feature/nouvelle-fonctionnalite

# Changer de branche
git checkout main
```

---

## 🚀 Jenkins

### Via l'interface web

```
# URL Jenkins
http://localhost:8080

# Lancer un build
Cliquer sur "Build Now"

# Voir les logs
Cliquer sur le numéro de build > Console Output
```

### Via ligne de commande

```bash
# Redémarrer Jenkins
sudo systemctl restart jenkins

# Arrêter Jenkins
sudo systemctl stop jenkins

# Démarrer Jenkins
sudo systemctl start jenkins

# Voir le statut
sudo systemctl status jenkins

# Voir les logs Jenkins
sudo tail -f /var/log/jenkins/jenkins.log
```

---

## 🗄️ MySQL (Base de données)

```bash
# Se connecter à MySQL depuis l'hôte
docker exec -it devops-db mysql -u root -prootpassword

# Depuis le conteneur
docker exec -it devops-db sh
mysql -u root -prootpassword
```

### Commandes SQL utiles

```sql
-- Lister les bases de données
SHOW DATABASES;

-- Utiliser la base de données
USE devops_db;

-- Lister les tables
SHOW TABLES;

-- Voir la structure d'une table
DESCRIBE products;

-- Voir les données
SELECT * FROM products;

-- Insérer un produit de test
INSERT INTO products (name, description, price, stock, created_at, updated_at) 
VALUES ('Laptop', 'Ordinateur portable', 999.99, 10, NOW(), NOW());

-- Compter les produits
SELECT COUNT(*) FROM products;

-- Supprimer tous les produits
DELETE FROM products;

-- Quitter MySQL
EXIT;
```

---

## 🧪 Tests manuels

### Test du backend

```bash
# Health check
curl http://localhost:8080/api/products/health

# Lister tous les produits
curl http://localhost:8080/api/products

# Créer un produit
curl -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Product",
    "description": "Description test",
    "price": 29.99,
    "stock": 50
  }'

# Récupérer un produit par ID
curl http://localhost:8080/api/products/1

# Mettre à jour un produit
curl -X PUT http://localhost:8080/api/products/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Updated Product",
    "description": "Updated description",
    "price": 39.99,
    "stock": 25
  }'

# Supprimer un produit
curl -X DELETE http://localhost:8080/api/products/1

# Rechercher des produits
curl "http://localhost:8080/api/products/search?name=test"
```

### Test du frontend

```bash
# Vérifier que Nginx répond
curl http://localhost:4200

# Tester le proxy vers le backend
curl http://localhost:4200/api/products/health
```

---

## 📋 Checklist de validation

```bash
# 1. Docker installé et fonctionnel
docker --version && docker compose version

# 2. Jenkins peut exécuter Docker
sudo -u jenkins docker ps

# 3. Les images se construisent
cd backend && docker build -t test-backend . && cd ..
cd frontend && docker build -t test-frontend . && cd ..

# 4. Docker Compose fonctionne
docker-compose up -d
docker-compose ps

# 5. Les services sont accessibles
curl http://localhost:8080/api/products/health
curl http://localhost:4200

# 6. La persistance fonctionne
# Créer un produit
# docker-compose down
# docker-compose up -d
# Vérifier que le produit existe toujours

# 7. Le pipeline Jenkins passe
# Lancer "Build Now" dans Jenkins
```

---

## 🆘 Résolution de problèmes courants

### Problème : Permission denied sur Docker socket

```bash
# Solution
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins

# Vérifier
sudo -u jenkins docker ps
```

### Problème : Port déjà utilisé

```bash
# Trouver quel processus utilise le port
sudo lsof -i :8080
sudo lsof -i :4200
sudo lsof -i :3306

# Tuer le processus
sudo kill -9 <PID>
```

### Problème : Conteneur ne démarre pas

```bash
# Voir les logs
docker-compose logs <service_name>

# Redémarrer le service
docker-compose restart <service_name>

# Reconstruire complètement
docker-compose down
docker-compose up -d --build
```

### Problème : Base de données corrompue

```bash
# Supprimer le volume et recréer
docker-compose down -v
docker-compose up -d
```

### Problème : Mémoire insuffisante

```bash
# Nettoyer Docker
docker system prune -a
docker volume prune

# Voir l'utilisation
docker system df
```

---

## 📚 Ressources

- **Docker Docs** : https://docs.docker.com/
- **Docker Compose** : https://docs.docker.com/compose/
- **Spring Boot** : https://spring.io/projects/spring-boot
- **Angular** : https://angular.io/
- **Jenkins** : https://www.jenkins.io/doc/
- **SonarQube** : https://docs.sonarqube.org/

---

Gardez ce fichier sous la main pendant votre développement et validation ! 🚀
