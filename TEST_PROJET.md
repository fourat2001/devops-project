# ✅ Tests du Projet - Guide Complet

## 🎯 Objectif

Ce guide vous permet de tester chaque composant du projet de manière systématique.

---

## 📋 Pré-requis

Avant de commencer les tests, vérifiez que vous avez :

- [ ] Docker installé et fonctionnel
- [ ] Docker Compose installé
- [ ] Le projet cloné localement
- [ ] Jenkins configuré (pour les tests CI/CD)

---

## 🧪 Test 1 : Vérification de l'environnement

### Commandes

```bash
# Test Docker
docker --version
# Résultat attendu : Docker version 20.x.x ou supérieur

# Test Docker Compose
docker compose version
# Résultat attendu : Docker Compose version 2.x.x

# Test permissions Docker
docker ps
# Résultat attendu : Liste des conteneurs (vide ou avec conteneurs)

# Test pour Jenkins
sudo -u jenkins docker ps
# Résultat attendu : Pas d'erreur "permission denied"
```

### Résultat attendu

✅ Toutes les commandes s'exécutent sans erreur

---

## 🧪 Test 2 : Construction de l'image Backend

### Commandes

```bash
cd backend
docker build -t test-backend:local .
```

### Vérifications

```bash
# Vérifier que l'image a été créée
docker images | grep test-backend

# Inspecter l'image
docker inspect test-backend:local

# Vérifier la taille
docker images test-backend:local --format "{{.Size}}"
```

### Résultat attendu

✅ Image créée avec succès
✅ Taille approximative : 200-250 MB
✅ Deux stages visibles dans les logs (build + runtime)

### Points à observer

- [ ] `FROM maven:3.9.5-eclipse-temurin-17 AS build` : étape 1
- [ ] `FROM eclipse-temurin:17-jre-alpine` : étape 2
- [ ] Téléchargement des dépendances Maven
- [ ] Compilation réussie : `BUILD SUCCESS`
- [ ] JAR copié dans l'image finale

---

## 🧪 Test 3 : Construction de l'image Frontend

### Commandes

```bash
cd frontend
docker build -t test-frontend:local .
```

### Vérifications

```bash
# Vérifier que l'image a été créée
docker images | grep test-frontend

# Vérifier la taille
docker images test-frontend:local --format "{{.Size}}"
```

### Résultat attendu

✅ Image créée avec succès
✅ Taille approximative : 25-35 MB
✅ Deux stages visibles dans les logs

### Points à observer

- [ ] `FROM node:18-alpine AS build` : étape 1
- [ ] `FROM nginx:alpine` : étape 2
- [ ] Installation des dépendances npm
- [ ] Build Angular réussi
- [ ] Fichiers statiques copiés vers Nginx

---

## 🧪 Test 4 : Démarrage avec Docker Compose

### Commandes

```bash
# Retour à la racine du projet
cd ..

# Démarrer tous les services
docker-compose up -d
```

### Vérifications

```bash
# Voir l'état des services
docker-compose ps

# Vérifier les logs
docker-compose logs

# Vérifier les logs d'un service spécifique
docker-compose logs db
docker-compose logs backend
docker-compose logs frontend
```

### Résultat attendu

```
NAME                  STATUS
devops-db             Up (healthy)
devops-backend        Up (healthy)
devops-frontend       Up
```

### Points à observer

#### MySQL (db)
- [ ] Conteneur démarré
- [ ] Healthcheck : "healthy"
- [ ] Logs : "ready for connections"
- [ ] Volume créé : `docker volume ls | grep mysql-data`

#### Backend
- [ ] Conteneur démarré après MySQL (depends_on)
- [ ] Healthcheck : "healthy"
- [ ] Logs : "Started BackendApplication"
- [ ] Connexion à MySQL réussie

#### Frontend
- [ ] Conteneur démarré après Backend (depends_on)
- [ ] Nginx démarré
- [ ] Logs : "start worker processes"

---

## 🧪 Test 5 : Vérification des réseaux

### Commandes

```bash
# Lister les réseaux
docker network ls

# Inspecter le réseau
docker network inspect devops-project_app-network
```

### Résultat attendu

✅ Réseau `devops-project_app-network` existe
✅ Les 3 conteneurs sont connectés à ce réseau
✅ Chaque conteneur a une IP assignée

### Vérification de la communication

```bash
# Depuis le backend, ping MySQL
docker exec devops-backend ping -c 3 db

# Depuis le frontend, ping le backend
docker exec devops-frontend ping -c 3 backend
```

✅ Toutes les commandes ping fonctionnent

---

## 🧪 Test 6 : Vérification des volumes

### Commandes

```bash
# Lister les volumes
docker volume ls | grep mysql

# Inspecter le volume
docker volume inspect devops-project_mysql-data
```

### Résultat attendu

✅ Volume `devops-project_mysql-data` existe
✅ Mountpoint visible (emplacement sur l'hôte)

---

## 🧪 Test 7 : Tests de l'API Backend

### Test 7.1 : Health Check

```bash
curl http://localhost:8080/api/products/health
```

**Résultat attendu** :
```
Backend API is running! ✅
```

### Test 7.2 : Liste des produits (GET)

```bash
curl http://localhost:8080/api/products
```

**Résultat attendu** :
```json
[]
```
(Liste vide au début)

### Test 7.3 : Créer un produit (POST)

```bash
curl -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop Dell",
    "description": "Ordinateur portable professionnel",
    "price": 999.99,
    "stock": 10
  }'
```

**Résultat attendu** :
```json
{
  "id": 1,
  "name": "Laptop Dell",
  "description": "Ordinateur portable professionnel",
  "price": 999.99,
  "stock": 10,
  "createdAt": "2024-...",
  "updatedAt": "2024-..."
}
```

### Test 7.4 : Récupérer le produit créé (GET)

```bash
curl http://localhost:8080/api/products/1
```

**Résultat attendu** : Le produit avec id=1

### Test 7.5 : Mettre à jour le produit (PUT)

```bash
curl -X PUT http://localhost:8080/api/products/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop Dell XPS",
    "description": "Version mise à jour",
    "price": 1099.99,
    "stock": 8
  }'
```

**Résultat attendu** : Le produit mis à jour

### Test 7.6 : Rechercher des produits (GET)

```bash
curl "http://localhost:8080/api/products/search?name=Dell"
```

**Résultat attendu** : Liste contenant le produit "Dell"

### Test 7.7 : Supprimer le produit (DELETE)

```bash
curl -X DELETE http://localhost:8080/api/products/1
```

**Résultat attendu** : Code HTTP 204 (No Content)

---

## 🧪 Test 8 : Tests du Frontend

### Test 8.1 : Page d'accueil

Ouvrir dans un navigateur :
```
http://localhost:4200
```

**Résultat attendu** :
- ✅ Page Angular s'affiche
- ✅ Titre : "Gestion de Produits - DevOps Project"
- ✅ Formulaire de création visible
- ✅ Liste des produits visible (vide ou avec données)

### Test 8.2 : Création d'un produit via le frontend

1. Remplir le formulaire :
   - Nom : "Souris Logitech"
   - Description : "Souris sans fil"
   - Prix : 29.99
   - Stock : 50

2. Cliquer sur "Créer le Produit"

**Résultat attendu** :
- ✅ Message de succès affiché
- ✅ Produit apparaît dans la liste
- ✅ Formulaire réinitialisé

### Test 8.3 : Suppression d'un produit

1. Cliquer sur "🗑️ Supprimer" pour un produit

**Résultat attendu** :
- ✅ Confirmation demandée
- ✅ Produit supprimé de la liste
- ✅ Compteur mis à jour

### Test 8.4 : Vérification du proxy Nginx

```bash
# Le frontend doit pouvoir appeler l'API via Nginx
curl http://localhost:4200/api/products/health
```

**Résultat attendu** :
```
Backend API is running! ✅
```

---

## 🧪 Test 9 : Test de Persistance (CRUCIAL)

### Étapes

```bash
# 1. Créer un produit via le frontend
# (Utiliser l'interface web)

# 2. Vérifier qu'il est dans la liste

# 3. Arrêter tous les services
docker-compose down

# 4. Vérifier que le volume existe toujours
docker volume ls | grep mysql-data

# 5. Redémarrer les services
docker-compose up -d

# 6. Attendre 30 secondes
sleep 30

# 7. Recharger le frontend : http://localhost:4200
```

**Résultat attendu** :
✅ Le produit créé est toujours présent après redémarrage

**Ce test prouve que** :
- Le volume MySQL fonctionne correctement
- Les données persistent après `docker-compose down`

---

## 🧪 Test 10 : Test de la Base de Données

### Connexion à MySQL

```bash
docker exec -it devops-db mysql -u root -prootpassword
```

### Commandes SQL

```sql
-- Afficher les bases de données
SHOW DATABASES;

-- Utiliser la base de données
USE devops_db;

-- Afficher les tables
SHOW TABLES;

-- Voir la structure de la table products
DESCRIBE products;

-- Voir tous les produits
SELECT * FROM products;

-- Compter les produits
SELECT COUNT(*) FROM products;

-- Quitter
EXIT;
```

**Résultat attendu** :
- ✅ Base de données `devops_db` existe
- ✅ Table `products` existe
- ✅ Données visibles

---

## 🧪 Test 11 : Test du Pipeline Jenkins

### Prérequis

- Jenkins installé et configuré
- Credentials DockerHub créés
- Credential SonarQube créé
- Projet Pipeline créé

### Étapes

1. Ouvrir Jenkins : `http://localhost:8080`
2. Aller dans le projet "DevOps-Pipeline"
3. Cliquer sur "Build Now"
4. Observer les stages

### Vérifications

**Stage 1 : Checkout**
- [ ] Code récupéré depuis Git
- [ ] Branche correcte

**Stage 2 : Maven Build**
- [ ] `mvn clean package` réussi
- [ ] JAR créé dans `backend/target/`
- [ ] Tests passent (si non skippés)

**Stage 3 : SonarQube Analysis**
- [ ] Connexion à SonarQube réussie
- [ ] Analyse complétée
- [ ] Résultats visibles sur SonarQube

**Stage 4 : Build Docker Image Backend**
- [ ] Image construite
- [ ] Tag avec BUILD_NUMBER
- [ ] Tag latest créé

**Stage 5 : Build Docker Image Frontend**
- [ ] Image construite
- [ ] Tag avec BUILD_NUMBER
- [ ] Tag latest créé

**Stage 6 : Push to DockerHub**
- [ ] Login DockerHub réussi
- [ ] Images backend poussées
- [ ] Images frontend poussées
- [ ] Logout réussi

**Stage 7 : Docker Compose Deploy**
- [ ] Anciens conteneurs arrêtés
- [ ] Nouveaux conteneurs démarrés
- [ ] Services "Up"

### Résultat final attendu

✅ Pipeline complète : Tous les stages au VERT
✅ Durée : 5-15 minutes (selon la machine)
✅ Images visibles sur DockerHub

---

## 🧪 Test 12 : Vérification sur DockerHub

### Étapes

1. Aller sur https://hub.docker.com/
2. Se connecter avec vos credentials
3. Aller dans "Repositories"

**Résultat attendu** :
- ✅ Repository `votre-username/devops-backend` existe
- ✅ Repository `votre-username/devops-frontend` existe
- ✅ Plusieurs tags visibles (latest, 1, 2, 3, ...)
- ✅ Date de dernière mise à jour récente

---

## 🧪 Test 13 : Test de Charge (Optionnel)

### Test simple avec Apache Bench

```bash
# Installer Apache Bench (si nécessaire)
sudo apt-get install apache2-utils

# Test de charge sur le backend
ab -n 1000 -c 10 http://localhost:8080/api/products/health

# Test de charge sur le frontend
ab -n 1000 -c 10 http://localhost:4200/
```

**Résultat attendu** :
- ✅ Toutes les requêtes réussies
- ✅ Temps de réponse acceptable
- ✅ Pas d'erreur 500

---

## 🧪 Test 14 : Test de Nettoyage

### Test de suppression complète

```bash
# Arrêter et supprimer tout
docker-compose down -v

# Vérifier que les conteneurs sont supprimés
docker ps -a | grep devops

# Vérifier que les volumes sont supprimés
docker volume ls | grep mysql-data

# Vérifier que le réseau est supprimé
docker network ls | grep devops
```

**Résultat attendu** :
✅ Aucun conteneur devops
✅ Aucun volume mysql-data (car -v utilisé)
✅ Aucun réseau devops

### Redémarrage après nettoyage

```bash
# Redémarrer
docker-compose up -d

# Attendre
sleep 30

# Vérifier
docker-compose ps
```

**Résultat attendu** :
✅ Tout redémarre proprement
❌ Les données sont perdues (car volume supprimé avec -v)

---

## 📊 Checklist complète de tests

### Environnement
- [ ] Docker installé et fonctionnel
- [ ] Docker Compose installé
- [ ] Permissions Docker correctes
- [ ] Jenkins configuré

### Images Docker
- [ ] Image backend construite
- [ ] Image frontend construite
- [ ] Tailles d'images optimales
- [ ] Multi-stage build visible

### Docker Compose
- [ ] Les 3 services démarrent
- [ ] MySQL healthy
- [ ] Backend healthy
- [ ] Frontend up
- [ ] Réseau créé
- [ ] Volume créé

### Application
- [ ] Backend accessible (port 8080)
- [ ] Frontend accessible (port 4200)
- [ ] API répond correctement
- [ ] CRUD fonctionne
- [ ] Connexion MySQL OK

### Persistance
- [ ] Données persistent après redémarrage
- [ ] Volume fonctionne
- [ ] Données perdues avec -v

### Jenkins
- [ ] Pipeline créée
- [ ] Credentials configurés
- [ ] Build déclenché
- [ ] Tous les stages passent
- [ ] Images sur DockerHub

### Validation finale
- [ ] Projet fonctionne en local
- [ ] Pipeline Jenkins passe
- [ ] Images sur DockerHub
- [ ] Documentation complète
- [ ] Code commenté
- [ ] Prêt pour la démonstration

---

## 🎯 Résultat final

Si tous les tests passent :

🎉 **FÉLICITATIONS !**

Votre projet est :
- ✅ Fonctionnel
- ✅ Dockerisé
- ✅ Automatisé avec Jenkins
- ✅ Prêt pour la validation

---

## 🆘 En cas d'échec

Consultez :
1. **FAQ.md** - Problèmes courants
2. **COMMANDES_UTILES.md** - Commandes de debug
3. **GUIDE_VALIDATION.md** - Explications détaillées

Ou utilisez le script de test automatisé :
```bash
bash scripts/test-api.sh
```

---

Bonne chance pour vos tests ! 🚀
