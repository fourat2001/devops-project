#!/bin/bash

echo "============================================"
echo "🚀 Démarrage automatique du projet DevOps"
echo "============================================"
echo ""

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Fonction pour afficher les messages
success() {
    echo -e "${GREEN}✅ $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

# Aller dans le répertoire du projet
cd /home/fourat/devops-project || exit 1

# Étape 1 : Pousser sur GitHub
info "Étape 1/3 : Push sur GitHub..."
if git push 2>&1; then
    success "Code poussé sur GitHub"
else
    error "Échec du push (peut-être besoin de credentials)"
    info "Continuons quand même..."
fi

echo ""

# Étape 2 : Arrêter les anciens conteneurs
info "Étape 2/3 : Nettoyage des anciens conteneurs..."
docker-compose down -v 2>/dev/null || true
success "Nettoyage terminé"

echo ""

# Étape 3 : Lancer Docker Compose
info "Étape 3/3 : Démarrage de Docker Compose (peut prendre 10-15 minutes)..."
info "Construction des images en cours..."

if docker-compose up -d --build; then
    success "Docker Compose démarré !"
    
    echo ""
    info "Attente du démarrage des services (60 secondes)..."
    sleep 60
    
    echo ""
    echo "============================================"
    echo "📊 État des services :"
    echo "============================================"
    docker-compose ps
    
    echo ""
    echo "============================================"
    echo "🎉 Projet démarré !"
    echo "============================================"
    echo ""
    echo "📍 URLs d'accès :"
    echo "   - Frontend : http://localhost:4200"
    echo "   - Backend  : http://localhost:8080"
    echo "   - API      : http://localhost:8080/api/products"
    echo ""
    echo "📋 Commandes utiles :"
    echo "   - Voir les logs     : docker-compose logs -f"
    echo "   - Arrêter           : docker-compose down"
    echo "   - Redémarrer        : docker-compose restart"
    echo ""
else
    error "Échec du démarrage de Docker Compose"
    echo ""
    info "Voir les logs avec : docker-compose logs"
    exit 1
fi
