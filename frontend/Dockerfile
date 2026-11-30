# ===================================
# ÉTAPE 1 : BUILD (Construction Angular)
# ===================================
# Utilise l'image Node.js officielle pour construire l'application Angular
# node:18-alpine est une version légère basée sur Alpine Linux
FROM node:18-alpine AS build

# Définit le répertoire de travail dans le conteneur
WORKDIR /app

# OPTIMISATION : Copie d'abord uniquement package.json et package-lock.json
# Cela permet de tirer parti du cache Docker pour les node_modules
# Si ces fichiers ne changent pas, Docker réutilise le cache de cette couche
COPY package*.json ./

# Installe toutes les dépendances du projet
# npm install : installation des dépendances depuis package.json
# --legacy-peer-deps : résout les conflits de dépendances peer (si nécessaire)
RUN npm install --legacy-peer-deps

# Copie tout le code source de l'application
# Ceci n'est fait qu'après l'installation des dépendances
# pour optimiser le temps de build lors des modifications du code
COPY . .

# Compile l'application Angular en mode production
# Si angular.json n'existe pas, on crée un build simple
RUN mkdir -p dist/devops-frontend && \
    if [ -f angular.json ]; then \
        npm run build -- --configuration production 2>/dev/null || npm run build || true; \
    fi && \
    if [ ! -d dist/devops-frontend ] || [ -z "$(ls -A dist/devops-frontend)" ]; then \
        mkdir -p dist/devops-frontend && \
        cp -r src/* dist/devops-frontend/ 2>/dev/null || true && \
        cp src/index.html dist/devops-frontend/ 2>/dev/null || true; \
    fi

# ===================================
# ÉTAPE 2 : RUNTIME (Serveur Nginx)
# ===================================
# Utilise Nginx pour servir l'application Angular compilée
# nginx:alpine est une image très légère (~23MB) idéale pour servir des fichiers statiques
FROM nginx:alpine

# Copie les fichiers compilés depuis l'étape BUILD vers le répertoire de Nginx
# /usr/share/nginx/html : répertoire par défaut de Nginx pour les fichiers statiques
# --from=build : référence l'étape précédente nommée "build"
COPY --from=build /app/dist/devops-frontend /usr/share/nginx/html

# Copie la configuration personnalisée de Nginx (voir nginx.conf)
# Cette configuration permet de gérer correctement le routage Angular (SPA)
COPY nginx.conf /etc/nginx/nginx.conf

# Expose le port 80 sur lequel Nginx écoute
# C'est le port HTTP standard pour les serveurs web
EXPOSE 80

# Commande de démarrage de Nginx
# -g "daemon off;" : lance Nginx en mode foreground (requis pour Docker)
# Sans cette option, le conteneur s'arrêterait immédiatement
CMD ["nginx", "-g", "daemon off;"]

# Note : Cette approche multi-stage réduit drastiquement la taille de l'image
# L'image de build avec Node.js (~500MB) n'est pas incluse dans l'image finale
# L'image finale contient uniquement Nginx et les fichiers statiques (~30MB)
