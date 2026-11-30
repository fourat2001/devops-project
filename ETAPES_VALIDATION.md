# ✅ Étapes de Validation - Projet DevOps

## 📅 À faire AVANT la prochaine séance

### Étape 1 : Installation de Docker ⏱️ 15 minutes

```bash
# Sur votre machine Ubuntu où Jenkins est installé
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Vérification
docker --version
docker compose version
```

**✅ Validation** : Les deux commandes affichent les versions sans erreur

---

### Étape 2 : Configuration des permissions Docker ⏱️ 5 minutes

```bash
# TRÈS IMPORTANT !
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins

# Attendre 1 minute puis tester
sudo -u jenkins docker ps
```

**✅ Validation** : La commande s'exécute sans erreur "permission denied"

---

### Étape 3 : Cloner ou créer le projet ⏱️ 5 minutes

```bash
# Si vous avez déjà un projet
cd votre-projet

# Sinon, cloner ce projet
git clone <url-de-votre-repo>
cd devops-project
```

**✅ Validation** : Le projet contient tous les fichiers listés ci-dessous

---

### Étape 4 : Modifier les variables ⏱️ 10 minutes

#### Dans `Jenkinsfile` :

```groovy
// LIGNE 25-26 : Remplacez par votre username DockerHub
DOCKER_IMAGE_BACKEND = 'VOTRE_USERNAME/devops-backend'
DOCKER_IMAGE_FRONTEND = 'VOTRE_USERNAME/devops-frontend'

// LIGNE 42 : Vérifiez l'URL de SonarQube
SONAR_HOST_URL = 'http://localhost:9000'  // ou l'IP de votre serveur
```

#### Dans `frontend/src/environments/environment.ts` :

```typescript
// Si vous testez avec Docker, changez en :
apiUrl: 'http://localhost:8080/api'
// Sinon laissez tel quel
```

**✅ Validation** : Vos informations personnelles sont dans les fichiers

---

### Étape 5 : Test local des Dockerfiles ⏱️ 20 minutes

```bash
# Backend
cd backend
docker build -t test-backend .
# Doit afficher "Successfully built" et "Successfully tagged"

# Frontend
cd ../frontend
docker build -t test-frontend .
# Doit afficher "Successfully built" et "Successfully tagged"

cd ..
```

**✅ Validation** : Les deux images se construisent sans erreur

**📝 À comprendre** :
- Pourquoi multi-stage build ?
- Que fait chaque instruction du Dockerfile ?

---

### Étape 6 : Test Docker Compose ⏱️ 15 minutes

```bash
# À la racine du projet
docker-compose up -d

# Attendre 1 minute puis vérifier
docker-compose ps
```

**Résultat attendu** :
```
NAME                  STATUS
devops-db             Up (healthy)
devops-backend        Up (healthy)  
devops-frontend       Up
```

**✅ Validation** : Les 3 services sont "Up"

**🌐 Tests dans le navigateur** :
- http://localhost:4200 → Page Angular
- http://localhost:8080/api/products → JSON (vide ou avec données)

---

### Étape 7 : Test de persistance ⏱️ 10 minutes

```bash
# 1. Ouvrir http://localhost:4200
# 2. Créer un produit avec le formulaire
# 3. Vérifier qu'il apparaît dans la liste

# 4. Arrêter les conteneurs
docker-compose down

# 5. Redémarrer
docker-compose up -d

# 6. Recharger http://localhost:4200
# 7. Le produit doit être toujours là !
```

**✅ Validation** : Les données persistent après redémarrage

**📝 À comprendre** :
- Comment fonctionne le volume `mysql-data` ?
- Que se passe-t-il avec `docker-compose down -v` ?

---

### Étape 8 : Configuration Jenkins ⏱️ 15 minutes

#### 8.1 Créer les Credentials DockerHub

1. Jenkins → **Manage Jenkins** → **Credentials**
2. Cliquer sur **(global)** → **Add Credentials**
3. Remplir :
   - Kind : `Username with password`
   - Username : `votre-username-dockerhub`
   - Password : `votre-mot-de-passe-dockerhub`
   - ID : `dockerhub-credentials`
4. **Save**

#### 8.2 Créer le Credential SonarQube

1. Dans Credentials → **Add Credentials**
2. Remplir :
   - Kind : `Secret text`
   - Secret : `votre-token-sonarqube`
   - ID : `sonarqube-token`
3. **Save**

**✅ Validation** : Les deux credentials apparaissent dans la liste

---

### Étape 9 : Pousser sur Git ⏱️ 10 minutes

```bash
# À la racine du projet
git add .
git commit -m "Projet DevOps complet avec Docker et Jenkins"
git push origin main
```

**✅ Validation** : Le code est sur votre repo Git privé

---

### Étape 10 : Créer le Pipeline Jenkins ⏱️ 10 minutes

1. Jenkins → **New Item**
2. Nom : `DevOps-Pipeline`
3. Type : **Pipeline**
4. Cocher : **GitHub project** (optionnel)
5. Dans **Pipeline** :
   - Definition : `Pipeline script from SCM`
   - SCM : `Git`
   - Repository URL : `votre-url-git`
   - Branch : `*/main`
   - Script Path : `Jenkinsfile`
6. **Save**

**✅ Validation** : Le projet apparaît dans le tableau de bord Jenkins

---

### Étape 11 : Test du Pipeline ⏱️ 20 minutes

```bash
# Dans Jenkins
1. Ouvrir le projet "DevOps-Pipeline"
2. Cliquer sur "Build Now"
3. Observer les stages

# Ou via Blue Ocean (optionnel)
http://localhost:8080/blue
```

**Résultat attendu** : Tous les stages passent au vert ✅

**Stages** :
1. ✅ Checkout
2. ✅ Maven Build
3. ✅ SonarQube Analysis
4. ✅ Build Docker Image Backend
5. ✅ Build Docker Image Frontend
6. ✅ Push to DockerHub
7. ✅ Docker Compose Deploy

**✅ Validation** : Pipeline complet en succès

---

## 📋 Checklist complète de préparation

Cochez chaque élément :

### Infrastructure
- [ ] Docker installé (`docker --version`)
- [ ] Docker Compose installé (`docker compose version`)
- [ ] Utilisateur jenkins dans le groupe docker
- [ ] Jenkins redémarré
- [ ] `sudo -u jenkins docker ps` fonctionne

### Code
- [ ] Projet complet cloné/créé
- [ ] Variables modifiées dans Jenkinsfile (username DockerHub)
- [ ] Backend fonctionne (Spring Boot)
- [ ] Frontend fonctionne (Angular)
- [ ] Code poussé sur Git privé

### Docker
- [ ] `backend/Dockerfile` existe et est commenté
- [ ] `frontend/Dockerfile` existe et est commenté
- [ ] `docker-compose.yml` existe avec les 3 services
- [ ] `depends_on` configuré correctement
- [ ] `volumes` configuré pour MySQL
- [ ] `networks` configuré
- [ ] Test local réussi : `docker-compose up -d`

### Tests manuels
- [ ] Backend image se construit : `docker build backend/`
- [ ] Frontend image se construit : `docker build frontend/`
- [ ] Docker Compose démarre : `docker-compose up -d`
- [ ] Les 3 services sont "Up" : `docker-compose ps`
- [ ] Frontend accessible : http://localhost:4200
- [ ] Backend accessible : http://localhost:8080/api/products
- [ ] Test de persistance réussi

### Jenkins
- [ ] Credential DockerHub créé (ID: dockerhub-credentials)
- [ ] Credential SonarQube créé (ID: sonarqube-token)
- [ ] Projet Pipeline créé dans Jenkins
- [ ] Jenkinsfile référencé depuis Git
- [ ] Premier build exécuté
- [ ] Tous les stages passent au vert

### DockerHub
- [ ] Images backend publiées sur DockerHub
- [ ] Images frontend publiées sur DockerHub
- [ ] Images visibles sur https://hub.docker.com/

---

## 🎯 Points clés à maîtriser pour la validation

### Sur les Dockerfiles

**Questions attendues** :

1. **Qu'est-ce qu'un multi-stage build ?**
   - Réponse : Technique pour séparer l'étape de construction (build) de l'étape d'exécution (runtime). Permet de réduire la taille de l'image finale en n'incluant que ce qui est nécessaire à l'exécution.

2. **Pourquoi copier pom.xml/package.json avant le code source ?**
   - Réponse : Optimisation du cache Docker. Si les dépendances ne changent pas, Docker réutilise le cache de cette couche, accélérant les builds suivants.

3. **Quelle est la différence entre ENTRYPOINT et CMD ?**
   - Réponse : ENTRYPOINT définit la commande principale (immuable), CMD définit les arguments par défaut (peuvent être surchargés).

4. **Pourquoi `nginx -g "daemon off;"` ?**
   - Réponse : Lance Nginx en mode foreground. Sans ça, le conteneur s'arrête immédiatement car Docker attend qu'un processus foreground tourne.

### Sur docker-compose.yml

**Questions attendues** :

1. **À quoi sert `depends_on` avec `condition: service_healthy` ?**
   - Réponse : Garantit que le service dépendant attend que le service parent soit non seulement démarré, mais aussi "healthy" (healthcheck réussi). Évite les erreurs de connexion.

2. **Comment fonctionne la persistance avec les volumes ?**
   - Réponse : Le volume `mysql-data` stocke les données MySQL sur l'hôte. Ces données survivent à `docker-compose down`. Seul `docker-compose down -v` supprime les volumes.

3. **Comment les services communiquent-ils ?**
   - Réponse : Via le réseau Docker `app-network`. Docker fournit un DNS interne qui résout les noms de services (db, backend, frontend) en adresses IP.

4. **Quel est l'ordre de démarrage des services ?**
   - Réponse : db → backend (attend db healthy) → frontend (attend backend healthy)

### Sur le Pipeline Jenkins

**Questions attendues** :

1. **Pourquoi utiliser des guillemets simples pour les secrets ?**
   - Réponse : Évite l'interpolation par Groovy. Les variables sont interprétées par le shell, ce qui protège les secrets.

2. **À quoi servent les variables d'environnement ?**
   - Réponse : Éviter les répétitions. Centralise les noms d'images, tokens, etc. Facilite la maintenance.

3. **Pourquoi `docker-compose down || true` ?**
   - Réponse : Continue l'exécution même si la commande échoue (si aucun conteneur n'existe). Le `|| true` retourne toujours un code de sortie 0.

4. **Quel est le rôle de chaque stage ?**
   - Checkout : Récupère le code depuis Git
   - Maven Build : Compile le backend et crée le JAR
   - SonarQube : Analyse la qualité du code
   - Build Image : Construit l'image Docker
   - Push DockerHub : Publie l'image
   - Docker Compose : Déploie les conteneurs

---

## 🚨 Problèmes courants et solutions

### 1. "permission denied" sur Docker socket

```bash
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

### 2. "Port already in use"

```bash
sudo lsof -i :8080  # ou :4200, :3306
sudo kill -9 <PID>
```

### 3. Backend ne se connecte pas à MySQL

- Vérifier que MySQL est "healthy" : `docker-compose ps`
- Vérifier les logs : `docker-compose logs db`
- Vérifier les variables d'environnement dans docker-compose.yml

### 4. Pipeline échoue à "Push to DockerHub"

- Vérifier que le credential existe : `dockerhub-credentials`
- Vérifier que l'username est correct dans Jenkinsfile
- Tester manuellement : `docker login`

### 5. Les données ne persistent pas

- Vérifier que le volume existe : `docker volume ls`
- Vérifier qu'il est bien mappé dans docker-compose.yml
- Ne PAS utiliser `docker-compose down -v`

---

## 📞 Le jour de la validation

### Ce qu'on vous demandera :

1. **Démonstration pratique** (15 min)
   - Lancer le pipeline Jenkins
   - Montrer que tout passe au vert
   - Montrer l'application fonctionnelle
   - Tester la persistance

2. **Explication du code** (20 min)
   - Dockerfile backend : ligne par ligne
   - Dockerfile frontend : ligne par ligne
   - docker-compose.yml : chaque section
   - Jenkinsfile : chaque stage

3. **Questions techniques** (15 min)
   - Pourquoi ce choix technique ?
   - Comment ça fonctionne ?
   - Que se passe-t-il si... ?

### Conseils :

- ✅ Soyez clair et précis
- ✅ Utilisez les termes techniques appropriés
- ✅ Si vous ne savez pas, dites-le honnêtement
- ✅ Faites des schémas si nécessaire
- ❌ Ne pas réciter sans comprendre
- ❌ Ne pas dire "je ne sais pas" sans avoir essayé d'expliquer

---

## 🎓 Pour aller plus loin (optionnel)

Si vous avez le temps :

- [ ] Ajouter des tests unitaires
- [ ] Ajouter un service Nginx comme reverse proxy
- [ ] Ajouter des variables d'environnement sécurisées (.env)
- [ ] Configurer HTTPS
- [ ] Ajouter un service de monitoring (Prometheus, Grafana)
- [ ] Implémenter un déploiement blue-green

---

## ✅ Résumé : Votre projet doit avoir

### Fichiers obligatoires :
```
devops-project/
├── backend/
│   ├── src/
│   ├── pom.xml
│   ├── Dockerfile          ⭐ COMMENTÉ
│   └── .dockerignore
├── frontend/
│   ├── src/
│   ├── package.json
│   ├── Dockerfile          ⭐ COMMENTÉ
│   ├── nginx.conf          ⭐ COMMENTÉ
│   └── .dockerignore
├── docker-compose.yml      ⭐ COMMENTÉ (depends_on, volumes, networks)
├── Jenkinsfile             ⭐ COMMENTÉ (tous les stages)
├── .gitignore
└── README.md
```

### Contraintes respectées :
- ✅ depends_on avec condition healthy
- ✅ volumes pour MySQL
- ✅ networks pour la communication
- ✅ Pipeline avec 6+ stages
- ✅ Variables d'environnement dans Jenkinsfile
- ✅ Guillemets simples pour les secrets

---

## 🎉 Bon courage !

**Rappelez-vous** : La validation porte sur **votre compréhension**, pas sur la complexité du code.

Mieux vaut un projet simple bien expliqué qu'un projet complexe mal compris !

---

**Date limite de préparation** : Avant la prochaine séance
**Durée estimée de préparation** : 2-3 heures
**Niveau de difficulté** : Moyen

Vous avez toutes les ressources nécessaires dans ce projet. Bonne préparation ! 🚀
