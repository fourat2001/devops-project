# ===================================
# ÉTAPE 1 : BUILD (Construction)
# ===================================
# Utilise l'image Maven officielle avec Java 17 pour compiler le projet
# Cette image contient Maven et le JDK nécessaires pour construire l'application
FROM maven:3.9.5-eclipse-temurin-17 AS build

# Définit le répertoire de travail dans le conteneur
# Toutes les commandes suivantes seront exécutées depuis ce répertoire
WORKDIR /app

# OPTIMISATION : Copie d'abord uniquement le fichier pom.xml
# Cela permet de tirer parti du cache Docker pour les dépendances
# Si le pom.xml ne change pas, Docker réutilise le cache de cette couche
COPY pom.xml .

# Télécharge toutes les dépendances Maven
# L'option -B active le mode batch (non-interactif)
# dependency:go-offline télécharge toutes les dépendances sans compiler
RUN mvn dependency:go-offline -B

# Copie le reste du code source dans le conteneur
# Ceci n'est fait qu'après le téléchargement des dépendances
# pour optimiser le temps de build lors des modifications du code
COPY src ./src

# Compile le projet et crée le fichier JAR
# mvn clean : nettoie les anciens builds
# package : compile, teste et package l'application en JAR
# -DskipTests : saute les tests (ils seront exécutés dans Jenkins)
RUN mvn clean package -DskipTests

# ===================================
# ÉTAPE 2 : RUNTIME (Exécution)
# ===================================
# Utilise une image Java plus légère pour l'exécution
# eclipse-temurin est une distribution OpenJDK de qualité production
# jre-alpine : version minimale avec seulement le runtime Java (pas le JDK complet)
FROM eclipse-temurin:17-jre-alpine

# Définit le répertoire de travail pour l'exécution
WORKDIR /app

# Copie uniquement le fichier JAR construit depuis l'étape BUILD
# --from=build : référence l'étape précédente nommée "build"
# Cela permet d'avoir une image finale beaucoup plus légère
# car elle ne contient pas Maven ni le code source
COPY --from=build /app/target/*.jar app.jar

# Expose le port 8080 sur lequel l'application Spring Boot écoute
# Cette instruction est documentaire et informe Docker du port utilisé
# Le port doit être publié avec -p ou dans docker-compose.yml
EXPOSE 8080

# Variables d'environnement par défaut
# Ces valeurs peuvent être surchargées au lancement du conteneur
ENV DB_HOST=db
ENV DB_NAME=devops_db
ENV DB_USER=root
ENV DB_PASSWORD=rootpassword

# Commande de démarrage de l'application
# ENTRYPOINT définit la commande principale (immuable)
# java -jar : lance l'application Java packagée
ENTRYPOINT ["java", "-jar", "app.jar"]

# Note : Cette approche multi-stage (build + runtime) réduit la taille de l'image
# L'image de build (~500MB) n'est pas incluse dans l'image finale (~200MB)
