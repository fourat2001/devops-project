# 🚀 GUIDE COMPLET JENKINS - ÉTAPE PAR ÉTAPE

## 📋 TABLE DES MATIÈRES

1. [Installation de Jenkins sur Ubuntu](#étape-1--installation-de-jenkins)
2. [Configuration initiale](#étape-2--configuration-initiale)
3. [Installation de Blue Ocean](#étape-3--installation-de-blue-ocean)
4. [Création du projet Pipeline](#étape-4--création-du-projet-pipeline)
5. [Configuration du pipeline](#étape-5--configuration-du-pipeline)
6. [Préparation pour la validation](#étape-6--préparation-pour-la-validation)
7. [Questions probables](#étape-7--questions-probables-du-correcteur)

---

## 🔧 ÉTAPE 1 : Installation de Jenkins

### 1.1 Prérequis - Installer Java 17

```bash
# Ouvre un terminal Ubuntu (WSL)
cd ~

# Mettre à jour le système
sudo apt update

# Installer Java 17 (requis pour Jenkins)
sudo apt install -y openjdk-17-jdk

# Vérifier l'installation
java -version
# Tu dois voir : openjdk version "17.x.x"
```

### 1.2 Ajouter le dépôt Jenkins

```bash
# Télécharger la clé GPG de Jenkins
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee \
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null

# Ajouter le dépôt Jenkins
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

# Mettre à jour les paquets
sudo apt update
```

### 1.3 Installer Jenkins

```bash
# Installer Jenkins
sudo apt install -y jenkins

# Démarrer Jenkins
sudo systemctl start jenkins

# Activer Jenkins au démarrage
sudo systemctl enable jenkins

# Vérifier que Jenkins est actif
sudo systemctl status jenkins
# Tu dois voir : "active (running)"
```

### 1.4 Ouvrir le port 8080

```bash
# Si tu as un firewall actif
sudo ufw allow 8080
sudo ufw status
```

---

## 🔐 ÉTAPE 2 : Configuration initiale

### 2.1 Récupérer le mot de passe initial

```bash
# Afficher le mot de passe administrateur
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

# COPIE CE MOT DE PASSE ! Il ressemble à : 3f8a9b2c1d4e5f6a7b8c9d0e1f2a3b4c
```

### 2.2 Accéder à Jenkins

1. **Ouvre ton navigateur** : http://localhost:8080
2. **Colle le mot de passe** copié à l'étape précédente
3. **Clique sur "Continue"**

### 2.3 Installer les plugins suggérés

1. Choisis : **"Install suggested plugins"**
2. ⏳ **Attends 5-10 minutes** (installation automatique)

### 2.4 Créer un compte administrateur

Remplis les champs :
```
Username: fourat
Password: [ton mot de passe]
Confirm password: [répète]
Full name: Fourat [Ton Nom]
E-mail: ton-email@exemple.com
```

Clique sur **"Save and Continue"**

### 2.5 Configuration de l'URL

```
Jenkins URL: http://localhost:8080/
```

Clique sur **"Save and Finish"** puis **"Start using Jenkins"**

---

## 🌊 ÉTAPE 3 : Installation de Blue Ocean

### 3.1 Installer le plugin Blue Ocean

1. Dans Jenkins, clique sur **"Manage Jenkins"** (à gauche)
2. Clique sur **"Plugins"** (ou "Manage Plugins")
3. Clique sur l'onglet **"Available plugins"**
4. Dans la barre de recherche, tape : **"Blue Ocean"**
5. ✅ **Coche la case** "Blue Ocean"
6. Clique sur **"Install without restart"**
7. ⏳ **Attends 2-3 minutes**
8. ✅ Coche **"Restart Jenkins when no jobs are running"**

### 3.2 Vérifier l'installation

1. Après redémarrage, retourne sur http://localhost:8080
2. Reconnecte-toi avec ton compte
3. Tu dois voir un **bouton "Open Blue Ocean"** à gauche 🎨

---

## 📦 ÉTAPE 4 : Création du projet Pipeline

### 4.1 Installer les outils nécessaires

#### A. Installer Docker dans Jenkins

```bash
# Ajouter l'utilisateur Jenkins au groupe docker
sudo usermod -aG docker jenkins

# Redémarrer Jenkins pour appliquer
sudo systemctl restart jenkins
```

#### B. Configurer Maven dans Jenkins

1. Va dans **"Manage Jenkins"** > **"Tools"**
2. Scroll jusqu'à **"Maven installations"**
3. Clique sur **"Add Maven"**
4. Paramètres :
   ```
   Name: Maven-3.9.5
   ☑ Install automatically
   Version: 3.9.5
   ```
5. Clique sur **"Save"**

### 4.2 Créer le projet Pipeline

1. Sur la page d'accueil Jenkins, clique sur **"New Item"**
2. **Nom du projet** : `FOURAT_[TON_NOM]_PROJET_DEVOPS`
   - Exemple : `FOURAT_BENALI_PROJET_DEVOPS`
3. Sélectionne **"Pipeline"**
4. Clique sur **"OK"**

### 4.3 Configurer les credentials DockerHub (optionnel pour push)

1. Va dans **"Manage Jenkins"** > **"Credentials"**
2. Clique sur **"(global)"** > **"Add Credentials"**
3. Remplis :
   ```
   Kind: Username with password
   Username: fourat2001
   Password: [ton mot de passe DockerHub]
   ID: dockerhub-credentials
   Description: DockerHub Credentials
   ```
4. Clique sur **"Create"**

---

## ⚙️ ÉTAPE 5 : Configuration du pipeline

### 5.1 Lier le pipeline au Jenkinsfile

1. Dans la configuration du projet, scroll jusqu'à **"Pipeline"**
2. Choisis **"Pipeline script from SCM"**
3. Paramètres :
   ```
   SCM: Git
   Repository URL: https://github.com/fourat2001/devops-project.git
   Credentials: (laisse vide si repo public, sinon ajoute credentials GitHub)
   Branch Specifier: */main
   Script Path: Jenkinsfile
   ```
4. Clique sur **"Save"**

### 5.2 Premier build

1. Clique sur **"Build Now"**
2. Clique sur le **numéro du build** (exemple : #1)
3. Clique sur **"Console Output"** pour voir les logs

---

## 📚 ÉTAPE 6 : Préparation pour la validation

### 6.1 Ce que tu DOIS savoir expliquer

#### A. Structure du Jenkinsfile

Ton fichier contient **6 stages** :

```groovy
pipeline {
    agent any  // ← EXPLIQUER : exécution sur n'importe quel agent Jenkins
    
    environment {  // ← EXPLIQUER : variables d'environnement globales
        DOCKER_HUB_USERNAME = 'fourat2001'
        BACKEND_IMAGE = "${DOCKER_HUB_USERNAME}/devops-backend"
        FRONTEND_IMAGE = "${DOCKER_HUB_USERNAME}/devops-frontend"
    }
    
    stages {
        // LES 6 STAGES À EXPLIQUER
    }
}
```

#### B. Explication de chaque stage

**🔹 STAGE 1 : Checkout Code**
```groovy
stage('Checkout Code') {
    steps {
        echo '📥 Récupération du code depuis GitHub...'
        checkout scm
    }
}
```
**Explication** :
- `checkout scm` : Clone le dépôt GitHub configuré dans Jenkins
- SCM = Source Code Management (Git dans notre cas)
- Cette étape récupère la dernière version du code

---

**🔹 STAGE 2 : Build Backend**
```groovy
stage('Build Backend') {
    steps {
        echo '🔨 Compilation du backend Spring Boot...'
        dir('backend') {
            sh 'mvn clean package -DskipTests'
        }
    }
}
```
**Explication** :
- `dir('backend')` : Change le répertoire de travail vers /backend
- `mvn clean package` : Compile le projet Maven et crée le fichier JAR
- `-DskipTests` : Skip les tests pour accélérer le build (les tests sont dans un autre stage)
- Résultat : fichier `target/backend-0.0.1-SNAPSHOT.jar`

---

**🔹 STAGE 3 : Run Tests**
```groovy
stage('Run Tests') {
    steps {
        echo '🧪 Exécution des tests unitaires...'
        dir('backend') {
            sh 'mvn test'
        }
    }
}
```
**Explication** :
- `mvn test` : Exécute tous les tests JUnit du projet
- Vérifie que le code fonctionne correctement
- Si un test échoue → le pipeline s'arrête ❌

---

**🔹 STAGE 4 : Build Docker Images**
```groovy
stage('Build Docker Images') {
    steps {
        echo '🐳 Construction des images Docker...'
        script {
            sh 'docker build -t ${BACKEND_IMAGE}:latest ./backend'
            sh 'docker build -t ${FRONTEND_IMAGE}:latest ./frontend'
        }
    }
}
```
**Explication** :
- `docker build -t` : Crée une image Docker avec un tag
- `${BACKEND_IMAGE}` : Variable d'environnement = fourat2001/devops-backend
- `:latest` : Tag de version (dernière version)
- `./backend` : Chemin du Dockerfile
- Résultat : 2 images Docker prêtes à être déployées

---

**🔹 STAGE 5 : Push to DockerHub (optionnel)**
```groovy
stage('Push to DockerHub') {
    when {
        expression { env.PUSH_TO_DOCKERHUB == 'true' }
    }
    steps {
        echo '📤 Push des images vers DockerHub...'
        script {
            docker.withRegistry('https://registry.hub.docker.com', 'dockerhub-credentials') {
                sh 'docker push ${BACKEND_IMAGE}:latest'
                sh 'docker push ${FRONTEND_IMAGE}:latest'
            }
        }
    }
}
```
**Explication** :
- `when { expression }` : Condition → n'exécute que si PUSH_TO_DOCKERHUB=true
- `docker.withRegistry()` : Se connecte à DockerHub avec les credentials
- `docker push` : Publie les images sur DockerHub
- Permet le déploiement sur d'autres serveurs

---

**🔹 STAGE 6 : Deploy with Docker Compose**
```groovy
stage('Deploy with Docker Compose') {
    steps {
        echo '🚀 Déploiement avec Docker Compose...'
        sh 'docker-compose down || true'
        sh 'docker-compose up -d'
    }
}
```
**Explication** :
- `docker-compose down` : Arrête les conteneurs existants
- `|| true` : Continue même si la commande échoue (si aucun conteneur n'existe)
- `docker-compose up -d` : Lance les conteneurs en mode détaché (background)
- Déploie : MySQL + Backend + Frontend

---

**🔹 POST : Actions après le build**
```groovy
post {
    success {
        echo '✅ Pipeline exécuté avec succès !'
    }
    failure {
        echo '❌ Le pipeline a échoué.'
    }
    always {
        echo '🧹 Nettoyage des ressources...'
        sh 'docker system prune -f || true'
    }
}
```
**Explication** :
- `success` : Exécuté seulement si tout réussit
- `failure` : Exécuté si une étape échoue
- `always` : Exécuté dans tous les cas
- `docker system prune -f` : Supprime les images/conteneurs inutilisés

---

### 6.2 Vocabulaire Groovy à connaître

| Mot-clé | Signification |
|---------|---------------|
| `pipeline` | Bloc principal définissant le pipeline |
| `agent any` | Exécute sur n'importe quel agent Jenkins disponible |
| `environment` | Définit des variables d'environnement globales |
| `stages` | Contient toutes les étapes du pipeline |
| `stage` | Une étape logique du pipeline (build, test, deploy) |
| `steps` | Actions concrètes à exécuter dans un stage |
| `sh` | Exécute une commande shell Linux |
| `script` | Bloc pour du code Groovy avancé |
| `dir()` | Change le répertoire de travail |
| `echo` | Affiche un message dans les logs |
| `when` | Condition d'exécution d'un stage |
| `post` | Actions à exécuter après le pipeline |

---

## ❓ ÉTAPE 7 : Questions probables du correcteur

### Question 1 : Qu'est-ce qu'un pipeline CI/CD ?

**Réponse** :
> Un pipeline CI/CD est un processus automatisé qui permet de :
> - **CI (Continuous Integration)** : Compiler, tester et intégrer le code automatiquement à chaque commit
> - **CD (Continuous Delivery/Deployment)** : Déployer automatiquement l'application

**Dans mon projet** :
- CI : Checkout → Build → Tests → Docker Build
- CD : Push DockerHub → Deploy avec Docker Compose

---

### Question 2 : Pourquoi utiliser Jenkins ?

**Réponse** :
> Jenkins automatise toutes les étapes répétitives :
> - Évite les erreurs humaines
> - Garantit que chaque commit est testé
> - Accélère le déploiement
> - Permet de détecter les bugs rapidement

---

### Question 3 : Expliquez `agent any`

**Réponse** :
> `agent any` signifie que Jenkins peut exécuter le pipeline sur n'importe quel agent (nœud) disponible. Dans une architecture distribuée, on pourrait avoir plusieurs machines (agents) qui exécutent des builds en parallèle.

---

### Question 4 : Pourquoi séparer Build et Tests ?

**Réponse** :
> - **Build** : Compile le code et crée le JAR
> - **Tests** : Exécute les tests unitaires
> 
> Séparation importante car :
> - Si la compilation échoue → pas besoin de lancer les tests
> - Logs plus clairs (on voit où ça a échoué)
> - Permet de skip les tests pendant le build (`-DskipTests`)

---

### Question 5 : Que fait `mvn clean package` ?

**Réponse** :
> - `mvn clean` : Supprime le dossier `target/` (anciens fichiers compilés)
> - `mvn package` : Compile le code + crée le fichier JAR
> 
> Résultat : `backend-0.0.1-SNAPSHOT.jar` dans `target/`

---

### Question 6 : Pourquoi multi-stage dans les Dockerfiles ?

**Réponse** :
> Un Dockerfile multi-stage réduit la taille de l'image finale :
> - **Stage 1 (build)** : Maven compile le code → image lourde (500 MB)
> - **Stage 2 (runtime)** : Copie seulement le JAR → image légère (200 MB)
> 
> On ne garde pas Maven dans l'image finale, seulement Java et le JAR.

---

### Question 7 : Que fait `docker-compose up -d` ?

**Réponse** :
> - `docker-compose up` : Lance tous les services définis dans `docker-compose.yml`
> - `-d` (detached) : Mode background (ne bloque pas le terminal)
> 
> Lance : MySQL → Backend → Frontend avec les dépendances configurées

---

### Question 8 : Pourquoi utiliser des variables d'environnement ?

**Réponse** :
> ```groovy
> environment {
>     DOCKER_HUB_USERNAME = 'fourat2001'
> }
> ```
> 
> Avantages :
> - Évite la duplication de code
> - Facilite les changements (un seul endroit à modifier)
> - Rend le code réutilisable

---

### Question 9 : Qu'est-ce que Blue Ocean ?

**Réponse** :
> Blue Ocean est une interface graphique moderne pour Jenkins qui :
> - Visualise le pipeline de manière claire (graphique)
> - Facilite le debugging (logs par stage)
> - Rend Jenkins plus accessible visuellement

---

### Question 10 : Comment gérer les secrets dans Jenkins ?

**Réponse** :
> Utilisation de **Credentials** dans Jenkins :
> - Stockage sécurisé des mots de passe DockerHub, GitHub
> - Référencés par ID : `dockerhub-credentials`
> - Ne jamais mettre les mots de passe en dur dans le Jenkinsfile

---

## 🎯 CHECKLIST FINALE

Avant la validation, vérifie que tu sais :

- [ ] Expliquer chaque ligne du Jenkinsfile
- [ ] Décrire les 6 stages du pipeline
- [ ] Différencier CI et CD
- [ ] Expliquer `agent any`, `environment`, `post`
- [ ] Justifier l'utilisation de Docker multi-stage
- [ ] Expliquer `mvn clean package -DskipTests`
- [ ] Décrire le rôle de `docker-compose`
- [ ] Montrer les logs Jenkins pour chaque stage
- [ ] Expliquer Blue Ocean
- [ ] Montrer que le projet fonctionne (http://localhost:4200)

---

## 🚀 COMMANDES UTILES

### Vérifier que Jenkins fonctionne
```bash
sudo systemctl status jenkins
```

### Redémarrer Jenkins
```bash
sudo systemctl restart jenkins
```

### Voir les logs Jenkins
```bash
sudo journalctl -u jenkins -f
```

### Tester le pipeline manuellement
```bash
cd /home/fourat/devops-project
mvn clean package -DskipTests  # Build backend
docker build -t test-backend ./backend  # Build image
docker-compose up -d  # Deploy
```

---

## 📞 AIDE RAPIDE

### Jenkins ne démarre pas ?
```bash
# Vérifier Java
java -version  # Doit afficher version 17

# Vérifier le port 8080
sudo netstat -tuln | grep 8080

# Réinstaller si besoin
sudo apt remove --purge jenkins
sudo apt install jenkins
```

### Blue Ocean ne s'affiche pas ?
1. Va dans **Manage Jenkins** > **Plugins**
2. Onglet **Installed plugins**
3. Cherche "Blue Ocean" → doit être installé
4. Si absent : réinstalle depuis **Available plugins**

### Le build échoue ?
1. Clique sur le **numéro du build**
2. Clique sur **Console Output**
3. Cherche les lignes rouges (erreurs)
4. Si problème Docker : vérifie que l'utilisateur jenkins est dans le groupe docker

---

## 🎓 CONSEILS POUR LA VALIDATION

1. **Lance un build avant la séance** pour vérifier que tout fonctionne
2. **Prépare une démo** : Montre le pipeline en action dans Blue Ocean
3. **Ouvre le Jenkinsfile** dans VS Code côté pour expliquer
4. **Teste l'application** : http://localhost:4200 doit fonctionner
5. **Revois ce guide** la veille de la validation

---

## 🏆 TU ES PRÊT !

Tu as maintenant :
- ✅ Jenkins installé et configuré
- ✅ Blue Ocean fonctionnel
- ✅ Pipeline CI/CD complet
- ✅ Explication ligne par ligne
- ✅ Réponses aux questions probables

**Bonne chance pour ta validation ! 🚀**
