#!/bin/bash

echo "============================================"
echo "💪 NETTOYAGE FORCÉ ET DÉMARRAGE"
echo "============================================"
echo ""

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

cd /home/fourat/devops-project || exit 1

# Étape 1 : Tuer tous les processus Docker
info "Étape 1/8 : Arrêt forcé de Docker Compose..."
docker-compose down -v --remove-orphans 2>/dev/null || true
success "Docker Compose arrêté"

echo ""

# Étape 2 : Arrêter TOUS les conteneurs
info "Étape 2/8 : Arrêt de tous les conteneurs..."
docker stop $(docker ps -aq) 2>/dev/null || true
success "Tous les conteneurs arrêtés"

echo ""

# Étape 3 : Supprimer TOUS les conteneurs
info "Étape 3/8 : Suppression de tous les conteneurs..."
docker rm -f $(docker ps -aq) 2>/dev/null || true
success "Tous les conteneurs supprimés"

echo ""

# Étape 4 : Libérer le port 3306 (MySQL)
info "Étape 4/8 : Libération du port 3306..."
sudo fuser -k 3306/tcp 2>/dev/null || true
success "Port 3306 libéré"

echo ""

# Étape 5 : Libérer le port 8080 (Backend)
info "Étape 5/8 : Libération du port 8080..."
sudo fuser -k 8080/tcp 2>/dev/null || true
success "Port 8080 libéré"

echo ""

# Étape 6 : Libérer le port 4200 (Frontend)
info "Étape 6/8 : Libération du port 4200..."
sudo fuser -k 4200/tcp 2>/dev/null || true
success "Port 4200 libéré"

echo ""

# Étape 7 : Nettoyer le système Docker
info "Étape 7/8 : Nettoyage du système Docker..."
docker system prune -af --volumes 2>/dev/null || true
success "Système Docker nettoyé"

echo ""

# Étape 8 : Démarrer Docker Compose
info "Étape 8/8 : Démarrage de Docker Compose..."
info "⏱️  Construction des images (peut prendre 10-15 minutes)..."
echo ""

if docker-compose up -d --build; then
    success "Docker Compose démarré !"
    
    echo ""
    info "⏱️  Attente du démarrage des services (90 secondes)..."
    
    for i in {1..90}; do
        echo -n "."
        sleep 1
    done
    echo ""
    
    echo ""
    echo "============================================"
    echo "📊 ÉTAT DES SERVICES :"
    echo "============================================"
    docker-compose ps
    
    echo ""
    echo "============================================"
    echo "🎉 PROJET DÉMARRÉ !"
    echo "============================================"
    echo ""
    echo "📍 URLs d'accès :"
    echo "   🌐 Frontend : http://localhost:4200"
    echo "   🔧 Backend  : http://localhost:8080"
    echo "   📡 API      : http://localhost:8080/api/products"
    echo ""
    
    # Test du backend
    echo "🧪 Test du backend dans 10 secondes..."
    sleep 10
    
    if curl -f http://localhost:8080/api/products/health 2>/dev/null; then
        success "Backend fonctionne ! ✅"
    else
        info "Backend pas encore prêt. Attendez 1-2 minutes."
        info "Logs : docker-compose logs -f backend"
    fi
    
else
    echo ""
    echo "❌ Erreur lors du démarrage"
    echo ""
    info "Voir les logs avec : docker-compose logs"
    exit 1
fi
