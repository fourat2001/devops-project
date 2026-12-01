# ⚡ INSTALLATION JENKINS - GUIDE RAPIDE

## 🎯 Les étapes en un coup d'œil

```
1. Installer Java 17           → 2 min
2. Installer Jenkins           → 5 min
3. Configuration initiale      → 5 min
4. Installer Blue Ocean        → 3 min
5. Créer le projet Pipeline    → 2 min
6. Lancer le premier build     → 5 min
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TOTAL                          → 22 min
```

---

## 📦 ÉTAPE 1 : Installer Java et Jenkins (7 minutes)

Ouvre un terminal Ubuntu (WSL) et copie-colle ces commandes :

```bash
# 1. Installer Java 17
sudo apt update
sudo apt install -y openjdk-17-jdk

# 2. Vérifier Java
java -version
# Tu dois voir : openjdk version "17.x.x"

# 3. Ajouter le dépôt Jenkins
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee \
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

# 4. Installer Jenkins
sudo apt update
sudo apt install -y jenkins

# 5. Démarrer Jenkins
sudo systemctl start jenkins
sudo systemctl enable jenkins

# 6. Vérifier que Jenkins tourne
sudo systemctl status jenkins
# Tu dois voir : "active (running)" en VERT
```

✅ **Jenkins est installé !**

---

## 🔐 ÉTAPE 2 : Configuration initiale (5 minutes)

### 1. Récupérer le mot de passe

```bash
# Affiche le mot de passe initial
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

# COPIE le mot de passe affiché (exemple : 3f8a9b2c1d4e5f6a7b8c9d0e1f2a3b4c)
```

### 2. Ouvrir Jenkins dans le navigateur

1. Ouvre : **http://localhost:8080**
2. Colle le mot de passe copié
3. Clique **"Continue"**

### 3. Installer les plugins

1. Choisis : **"Install suggested plugins"**
2. ⏳ Attends 5 minutes (installation automatique)

### 4. Créer ton compte admin

Remplis :
```
Username: fourat
Password: [ton mot de passe]
Full name: Fourat [Ton Nom]
E-mail: ton-email@exemple.com
```

Clique **"Save and Continue"** → **"Save and Finish"** → **"Start using Jenkins"**

✅ **Jenkins est configuré !**

---

## 🌊 ÉTAPE 3 : Installer Blue Ocean (3 minutes)

1. Dans Jenkins, clique **"Manage Jenkins"** (menu gauche)
2. Clique **"Plugins"**
3. Onglet **"Available plugins"**
4. Cherche : **"Blue Ocean"**
5. ✅ Coche la case
6. Clique **"Install without restart"**
7. ⏳ Attends 2 minutes
8. ✅ Coche **"Restart Jenkins when no jobs are running"**

Après redémarrage :
- Reconnecte-toi sur http://localhost:8080
- Tu verras le bouton **"Open Blue Ocean"** 🎨

✅ **Blue Ocean est installé !**

---

## 🐳 ÉTAPE 4 : Préparer Docker pour Jenkins (2 minutes)

```bash
# Ajouter Jenkins au groupe docker
sudo usermod -aG docker jenkins

# Redémarrer Jenkins
sudo systemctl restart jenkins

# Attends 30 secondes puis reconnecte-toi
```

✅ **Docker est accessible à Jenkins !**

---

## 📦 ÉTAPE 5 : Créer le projet Pipeline (2 minutes)

1. Sur la page d'accueil Jenkins, clique **"New Item"**

2. Remplis :
   ```
   Nom : FOURAT_[TON_NOM]_PROJET_DEVOPS
   Type : Pipeline
   ```
   Exemple : `FOURAT_BENALI_PROJET_DEVOPS`

3. Clique **"OK"**

4. Dans **"Pipeline"** (en bas), configure :
   ```
   Definition: Pipeline script from SCM
   SCM: Git
   Repository URL: https://github.com/fourat2001/devops-project.git
   Branch: */main
   Script Path: Jenkinsfile
   ```

5. Clique **"Save"**

✅ **Projet créé !**

---

## 🚀 ÉTAPE 6 : Lancer le premier build (5 minutes)

1. Clique **"Build Now"** (menu gauche)

2. Clique sur le **numéro du build** (exemple : #1)

3. Clique **"Console Output"** pour voir les logs en temps réel

4. Attends que toutes les étapes se terminent :
   ```
   ✅ Checkout Code
   ✅ Build Backend
   ✅ Run Tests
   ✅ Build Docker Images
   ⏭️ Push to DockerHub (skipped)
   ✅ Deploy with Docker Compose
   ```

5. Si tu vois **"Finished: SUCCESS"** en bleu → tout fonctionne ! 🎉

✅ **Pipeline opérationnel !**

---

## 🎨 VISUALISER DANS BLUE OCEAN

1. Clique sur **"Open Blue Ocean"** (menu gauche)
2. Clique sur ton projet
3. Tu verras un graphique visuel avec les 6 stages :

```
📥 Checkout → 🔨 Build → 🧪 Tests → 🐳 Docker → 📤 Push → 🚀 Deploy
```

---

## 📋 VÉRIFICATION FINALE

Teste que tout fonctionne :

```bash
# 1. Vérifie que les conteneurs tournent
docker ps

# Tu dois voir :
# - devops-db (MySQL)
# - devops-backend (Spring Boot)
# - devops-frontend (Nginx)
```

```bash
# 2. Teste le frontend
# Ouvre : http://localhost:4200
# Tu dois voir l'interface CRUD avec formulaire et tableau
```

---

## ❌ RÉSOLUTION DE PROBLÈMES

### Jenkins ne démarre pas ?
```bash
# Vérifier Java
java -version  # Doit afficher 17.x.x

# Si pas Java 17 :
sudo apt install -y openjdk-17-jdk
```

### Le build échoue avec "docker: permission denied" ?
```bash
# Ajouter jenkins au groupe docker
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

### Blue Ocean n'apparaît pas ?
```bash
# Redémarrer Jenkins
sudo systemctl restart jenkins

# Attends 1 minute puis reconnecte-toi
```

### Le port 8080 est déjà utilisé ?
```bash
# Trouver quel processus utilise le port
sudo lsof -i :8080

# Tuer le processus (remplace PID par le numéro affiché)
sudo kill -9 PID

# Redémarrer Jenkins
sudo systemctl start jenkins
```

---

## 🎓 POUR LA VALIDATION

### Ce que le correcteur va vérifier :

1. **Jenkins fonctionne** → http://localhost:8080
2. **Blue Ocean installé** → Bouton visible
3. **Projet bien nommé** → `FOURAT_[NOM]_PROJET_DEVOPS`
4. **Pipeline exécuté avec succès** → Build vert ✅
5. **Tu sais expliquer** → Chaque ligne du Jenkinsfile

### Questions probables :

| Question | Réponse courte |
|----------|----------------|
| **C'est quoi `agent any` ?** | Exécute le pipeline sur n'importe quel agent Jenkins |
| **Pourquoi 6 stages ?** | Checkout → Build → Test → Docker Build → Push → Deploy |
| **C'est quoi `mvn clean package` ?** | Compile le code et crée le fichier JAR |
| **Pourquoi `-DskipTests` dans Build ?** | On teste dans un stage séparé (stage "Run Tests") |
| **C'est quoi `docker-compose up -d` ?** | Lance tous les conteneurs en arrière-plan |
| **Pourquoi utiliser Docker multi-stage ?** | Réduit la taille de l'image (garde seulement le JAR, pas Maven) |

### Prépare-toi à :

1. **Montrer Blue Ocean** avec le graphique du pipeline
2. **Expliquer le Jenkinsfile** ligne par ligne (voir GUIDE_JENKINS_COMPLET.md)
3. **Lancer un build** en direct
4. **Montrer l'application** qui tourne sur http://localhost:4200

---

## 📚 DOCUMENTS À LIRE

- **GUIDE_JENKINS_COMPLET.md** → Explication détaillée ligne par ligne
- **EXPLICATION_DOCKERFILES.md** → Comprendre les Dockerfiles multi-stage
- **GUIDE_VALIDATION.md** → Préparation complète pour la validation

---

## ✅ CHECKLIST AVANT VALIDATION

- [ ] Jenkins installé et accessible (http://localhost:8080)
- [ ] Blue Ocean installé et visible
- [ ] Projet Pipeline créé avec le bon nom
- [ ] Au moins 1 build réussi (vert ✅)
- [ ] Application accessible (http://localhost:4200)
- [ ] Tu sais expliquer chaque stage du Jenkinsfile
- [ ] Tu sais expliquer les commandes Maven
- [ ] Tu comprends le rôle de docker-compose

---

## 🚀 COMMANDES ULTRA-RAPIDES

### Tout installer d'un coup (copie-colle)
```bash
sudo apt update && \
sudo apt install -y openjdk-17-jdk && \
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null && \
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/ | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null && \
sudo apt update && \
sudo apt install -y jenkins && \
sudo systemctl start jenkins && \
sudo systemctl enable jenkins && \
sudo usermod -aG docker jenkins && \
sudo systemctl restart jenkins && \
echo "✅ Jenkins installé ! Mot de passe ci-dessous :" && \
sleep 10 && \
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

### Vérifier que tout fonctionne
```bash
# Jenkins actif ?
sudo systemctl status jenkins | grep "active (running)"

# Docker accessible ?
sudo -u jenkins docker ps

# Application qui tourne ?
curl -s http://localhost:4200 | head -n 5
```

---

## 🎯 RÉSUMÉ EN 3 POINTS

1. **Installation** : Java 17 → Jenkins → Blue Ocean (15 min)
2. **Configuration** : Projet Pipeline → Lier GitHub → Build (5 min)
3. **Validation** : Expliquer Jenkinsfile + montrer Blue Ocean (préparation 30 min)

---

**🏆 TU ES PRÊT POUR LA VALIDATION !**

Bon courage ! 🚀
