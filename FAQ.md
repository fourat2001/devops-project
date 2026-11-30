# ❓ FAQ - Questions Fréquentes

## 🐳 Docker et Docker Compose

### Q1 : Quelle est la différence entre une image et un conteneur ?

**Réponse** :
- **Image** : Template en lecture seule, comme une "recette". Créée avec `docker build`.
- **Conteneur** : Instance d'une image en cours d'exécution. Créé avec `docker run`.

**Analogie** : 
- Image = Classe (en POO)
- Conteneur = Instance de la classe

---

### Q2 : Pourquoi utiliser multi-stage build ?

**Réponse** :
- **Réduction de la taille** : Image finale 60-80% plus petite
- **Sécurité** : Pas d'outils de build en production
- **Performance** : Image plus légère = déploiement plus rapide

**Exemple** :
- Stage 1 (build) : Maven + JDK = 500 MB
- Stage 2 (runtime) : JRE uniquement = 200 MB

---

### Q3 : Que signifie "daemon off" dans Nginx ?

**Réponse** :
```dockerfile
CMD ["nginx", "-g", "daemon off;"]
```

- Par défaut, Nginx se lance en arrière-plan (daemon)
- Docker a besoin d'un processus foreground pour garder le conteneur actif
- `daemon off` force Nginx à rester au premier plan
- **Sans ça** : Le conteneur s'arrête immédiatement

---

### Q4 : Comment fonctionne le cache Docker ?

**Réponse** :

Docker met en cache chaque couche (instruction du Dockerfile).

**Optimisation** :
```dockerfile
# ❌ Mauvais : chaque changement de code invalide le cache
COPY . .
RUN mvn clean package

# ✅ Bon : les dépendances sont mises en cache
COPY pom.xml .
RUN mvn dependency:go-offline  # Cache si pom.xml ne change pas
COPY src ./src
RUN mvn clean package
```

---

### Q5 : Pourquoi depends_on avec condition: service_healthy ?

**Réponse** :

**Sans condition** :
```yaml
depends_on:
  - db  # Attend juste que le conteneur démarre
```
❌ Problème : Le backend démarre alors que MySQL n'est pas encore prêt → Erreur de connexion

**Avec condition** :
```yaml
depends_on:
  db:
    condition: service_healthy  # Attend que le healthcheck réussisse
```
✅ Solution : Le backend attend que MySQL accepte des connexions

---

### Q6 : Comment fonctionnent les volumes Docker ?

**Réponse** :

**Volume nommé** (recommandé) :
```yaml
volumes:
  - mysql-data:/var/lib/mysql
```
- Géré par Docker
- Persiste après `docker-compose down`
- Emplacement : `/var/lib/docker/volumes/`

**Bind mount** :
```yaml
volumes:
  - ./data:/var/lib/mysql
```
- Répertoire de l'hôte monté dans le conteneur
- Utile pour le développement

---

### Q7 : Comment les services communiquent dans Docker Compose ?

**Réponse** :

Docker Compose crée un réseau par défaut où chaque service est accessible par son nom.

**Exemple** :
```yaml
services:
  db:
    image: mysql
  backend:
    image: backend
    environment:
      DB_HOST: db  # ← Nom du service
```

Docker résout `db` → IP du conteneur MySQL (ex: 172.18.0.2)

---

## 🏗️ Jenkins et CI/CD

### Q8 : Pourquoi utiliser des guillemets simples pour les secrets ?

**Réponse** :

**Guillemets doubles** (❌ Mauvais) :
```groovy
sh "echo $DOCKERHUB_CREDENTIALS_PSW"
```
- Groovy interpole la variable
- Le secret peut apparaître dans les logs

**Guillemets simples** (✅ Bon) :
```groovy
sh 'echo $DOCKERHUB_CREDENTIALS_PSW'
```
- Pas d'interpolation par Groovy
- Variable interprétée par le shell
- Plus sécurisé

---

### Q9 : À quoi sert ${BUILD_NUMBER} ?

**Réponse** :

Variable Jenkins qui s'incrémente à chaque build.

**Utilisation** :
```groovy
IMAGE_TAG = "${BUILD_NUMBER}"
```

**Avantage** :
- Versioning automatique des images
- `backend:1`, `backend:2`, `backend:3`, ...
- Permet le rollback facilement

---

### Q10 : Comment Jenkins accède-t-il à Docker ?

**Réponse** :

Jenkins doit avoir accès au socket Docker :

```bash
# 1. Ajouter jenkins au groupe docker
sudo usermod -aG docker jenkins

# 2. Redémarrer Jenkins
sudo systemctl restart jenkins
```

**Vérification** :
```bash
sudo -u jenkins docker ps
```

**Sans ça** : `permission denied` sur `/var/run/docker.sock`

---

### Q11 : Que fait credentials() dans Jenkins ?

**Réponse** :

```groovy
DOCKERHUB_CREDENTIALS = credentials('dockerhub-credentials')
```

- Récupère le credential stocké dans Jenkins (ID: 'dockerhub-credentials')
- Crée automatiquement 2 variables :
  - `DOCKERHUB_CREDENTIALS_USR` : username
  - `DOCKERHUB_CREDENTIALS_PSW` : password
- Jenkins masque automatiquement les valeurs dans les logs

---

## 🔧 Application (Spring Boot + Angular)

### Q12 : Comment Spring Boot se connecte-t-il à MySQL ?

**Réponse** :

**application.properties** :
```properties
spring.datasource.url=jdbc:mysql://${DB_HOST:localhost}:3306/${DB_NAME:devops_db}
```

**Syntaxe** : `${VAR:default}`
- `DB_HOST` : variable d'environnement
- `localhost` : valeur par défaut si la variable n'existe pas

**Dans Docker Compose** :
```yaml
environment:
  DB_HOST: db  # Nom du service MySQL
```

Spring Boot utilise `db` comme hostname.

---

### Q13 : Comment Angular appelle-t-il le backend ?

**Réponse** :

**En développement** (sans Docker) :
```typescript
apiUrl: 'http://localhost:8080/api'
```

**Dans Docker** :
Le frontend utilise Nginx comme proxy.

**nginx.conf** :
```nginx
location /api/ {
    proxy_pass http://backend:8080;
}
```

Requête frontend : `http://localhost:4200/api/products`
↓ Nginx proxy ↓
Devient : `http://backend:8080/api/products`

---

### Q14 : Qu'est-ce que CORS et pourquoi est-il nécessaire ?

**Réponse** :

**CORS** = Cross-Origin Resource Sharing

**Problème** :
- Frontend : `http://localhost:4200`
- Backend : `http://localhost:8080`
- Origine différente → Navigateur bloque par sécurité

**Solution** (Backend) :
```java
@CrossOrigin(origins = "http://localhost:4200")
```

Permet au frontend d'accéder au backend.

---

## 🗄️ Base de données

### Q15 : Comment tester que MySQL est prêt ?

**Réponse** :

**Healthcheck dans docker-compose.yml** :
```yaml
healthcheck:
  test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-prootpassword"]
  interval: 10s
  timeout: 5s
  retries: 5
```

**Manuellement** :
```bash
docker exec devops-db mysqladmin ping -h localhost -prootpassword
```

**Résultat** : `mysqld is alive` = MySQL est prêt

---

### Q16 : Comment vérifier la persistance des données ?

**Réponse** :

**Test** :
```bash
# 1. Créer un produit via le frontend

# 2. Arrêter les conteneurs
docker-compose down

# 3. Vérifier que le volume existe
docker volume ls | grep mysql-data

# 4. Redémarrer
docker-compose up -d

# 5. Recharger le frontend
# Le produit doit être toujours là !
```

**Explication** :
Le volume `mysql-data` persiste sur l'hôte.

---

### Q17 : Comment accéder à MySQL depuis l'hôte ?

**Réponse** :

**docker-compose.yml** :
```yaml
db:
  ports:
    - "3306:3306"  # Port exposé
```

**Connexion** :
```bash
mysql -h 127.0.0.1 -P 3306 -u root -prootpassword

# Ou via Docker
docker exec -it devops-db mysql -u root -prootpassword
```

---

## 🛠️ Troubleshooting

### Q18 : "permission denied" sur Docker socket

**Cause** :
L'utilisateur n'a pas accès au socket Docker.

**Solution** :
```bash
sudo usermod -aG docker $USER
sudo usermod -aG docker jenkins
newgrp docker  # ou se reconnecter
```

---

### Q19 : "Port already in use"

**Cause** :
Un autre processus utilise déjà le port.

**Solution** :
```bash
# Trouver le processus
sudo lsof -i :8080

# Tuer le processus
sudo kill -9 <PID>

# Ou changer le port dans docker-compose.yml
ports:
  - "8081:8080"  # Utiliser 8081 au lieu de 8080
```

---

### Q20 : Backend ne se connecte pas à MySQL

**Causes possibles** :

1. **MySQL pas encore prêt**
   - Solution : Ajouter healthcheck et depends_on

2. **Mauvais hostname**
   ```yaml
   # ❌ Mauvais
   DB_HOST: localhost
   
   # ✅ Bon
   DB_HOST: db  # Nom du service
   ```

3. **Mauvais mot de passe**
   - Vérifier que les variables d'environnement correspondent

**Debug** :
```bash
# Logs du backend
docker-compose logs backend

# Ping MySQL depuis backend
docker exec -it devops-backend ping db
```

---

### Q21 : Frontend ne charge pas

**Causes possibles** :

1. **Nginx mal configuré**
   - Vérifier nginx.conf

2. **Build Angular échoué**
   - Vérifier les logs : `docker-compose logs frontend`

3. **Port mal configuré**
   ```yaml
   # Vérifier
   ports:
     - "4200:80"  # host:container
   ```

**Debug** :
```bash
# Entrer dans le conteneur
docker exec -it devops-frontend sh

# Vérifier les fichiers
ls /usr/share/nginx/html

# Tester Nginx
curl localhost
```

---

### Q22 : Pipeline Jenkins échoue à "Push to DockerHub"

**Causes possibles** :

1. **Credentials incorrects**
   - Vérifier dans Jenkins : Manage Jenkins > Credentials

2. **Nom d'image incorrect**
   ```groovy
   // Doit correspondre à votre username DockerHub
   DOCKER_IMAGE_BACKEND = 'votre-username/devops-backend'
   ```

3. **Pas connecté à DockerHub**
   ```groovy
   // Vérifier
   sh 'echo $DOCKERHUB_CREDENTIALS_PSW | docker login ...'
   ```

**Debug** :
```bash
# Tester manuellement
docker login
docker push <image>
```

---

### Q23 : SonarQube Analysis échoue

**Causes possibles** :

1. **SonarQube pas démarré**
   - Vérifier : `curl http://localhost:9000`

2. **Token invalide**
   - Vérifier dans Jenkins credentials

3. **URL incorrecte**
   ```groovy
   SONAR_HOST_URL = 'http://localhost:9000'  # Vérifier
   ```

---

## 💡 Bonnes pratiques

### Q24 : Dois-je commiter node_modules/ ou target/ ?

**Non !** ❌

**.gitignore** :
```
backend/target/
frontend/node_modules/
frontend/dist/
```

**Raison** :
- Fichiers générés (pas le code source)
- Très gros (gaspillage d'espace)
- Recréés lors du build

---

### Q25 : Comment sécuriser les secrets ?

**❌ Ne JAMAIS faire** :
```groovy
// Hardcoder les secrets
sh "docker login -u myuser -p mypassword"
```

**✅ Toujours faire** :
```groovy
// Utiliser Jenkins Credentials
DOCKERHUB_CREDENTIALS = credentials('dockerhub-credentials')
sh 'echo $DOCKERHUB_CREDENTIALS_PSW | docker login ...'
```

---

### Q26 : Dois-je exposer tous les ports ?

**Non, seulement ceux nécessaires**.

```yaml
# Frontend : accessible depuis l'hôte
frontend:
  ports:
    - "4200:80"  # ✅

# Backend : accessible depuis l'hôte (pour tests)
backend:
  ports:
    - "8080:8080"  # ✅ (optionnel en prod)

# MySQL : PAS besoin d'être exposé
db:
  # ports:
  #   - "3306:3306"  # ❌ Pas nécessaire
  # Accessible via le réseau Docker uniquement
```

---

### Q27 : Comment gérer plusieurs environnements (dev, staging, prod) ?

**Solution 1** : Plusieurs fichiers docker-compose

```
docker-compose.yml          # Développement
docker-compose.staging.yml  # Staging
docker-compose.prod.yml     # Production
```

**Lancement** :
```bash
docker-compose -f docker-compose.prod.yml up -d
```

**Solution 2** : Variables d'environnement

```yaml
environment:
  - ENV=${ENVIRONMENT:-development}
```

```bash
ENVIRONMENT=production docker-compose up -d
```

---

## 🎓 Pour aller plus loin

### Q28 : Comment scaler l'application ?

**Avec Docker Compose** :
```bash
docker-compose up -d --scale backend=3
```

Crée 3 instances du backend.

**Load Balancer nécessaire** :
- Nginx
- HAProxy
- Traefik

---

### Q29 : Différence entre Docker Compose et Kubernetes ?

**Docker Compose** :
- Simple
- Machine unique
- Développement et petites productions

**Kubernetes** :
- Complexe
- Cluster multi-machines
- Haute disponibilité
- Auto-scaling
- Production à grande échelle

---

### Q30 : Que faire après ce projet ?

**Étapes suivantes** :

1. ✅ Ajouter des tests d'intégration
2. ✅ Implémenter HTTPS avec Let's Encrypt
3. ✅ Ajouter Prometheus + Grafana (monitoring)
4. ✅ Migrer vers Kubernetes
5. ✅ Implémenter GitOps avec ArgoCD
6. ✅ Ajouter un service de logs (ELK Stack)

---

Vous avez d'autres questions ? N'hésitez pas à les poser ! 🚀
