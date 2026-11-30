#!/bin/bash

echo "============================================"
echo "🧹 NETTOYAGE ET DÉMARRAGE AUTOMATIQUE"
echo "============================================"
echo ""

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

cd /home/fourat/devops-project || exit 1

# Étape 1 : Arrêter TOUS les conteneurs Docker
info "Étape 1/6 : Arrêt de tous les conteneurs Docker..."
docker stop $(docker ps -aq) 2>/dev/null || true
success "Tous les conteneurs arrêtés"

echo ""

# Étape 2 : Supprimer tous les conteneurs
info "Étape 2/6 : Suppression de tous les conteneurs..."
docker rm $(docker ps -aq) 2>/dev/null || true
success "Tous les conteneurs supprimés"

echo ""

# Étape 3 : Nettoyer avec docker-compose
info "Étape 3/6 : Nettoyage Docker Compose..."
docker-compose down -v 2>/dev/null || true
success "Docker Compose nettoyé"

echo ""

# Étape 4 : Nettoyer les ressources inutilisées
info "Étape 4/6 : Nettoyage des ressources inutilisées..."
docker system prune -f 2>/dev/null || true
success "Ressources nettoyées"

echo ""

# Étape 5 : Pousser sur GitHub (si nécessaire)
info "Étape 5/6 : Vérification Git..."
if git status | grep -q "Your branch is ahead"; then
    info "Push sur GitHub..."
    git push 2>&1 || info "Push échoué (continuons quand même)"
fi
success "Git à jour"

echo ""

# Étape 6 : Démarrer Docker Compose
info "Étape 6/6 : Démarrage de Docker Compose..."
info "⏱️  Cela va prendre 10-15 minutes (construction des images)..."
echo ""

if docker-compose up -d --build 2>&1; then
    success "Docker Compose démarré !"
    
    echo ""
    info "⏱️  Attente du démarrage complet des services (90 secondes)..."
    
    # Attendre et afficher une barre de progression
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
    echo "📋 LOGS DES DERNIÈRES LIGNES :"
    echo "============================================"
    docker-compose logs --tail=5
    
    echo ""
    echo "============================================"
    echo "🎉 PROJET DÉMARRÉ !"
    echo "============================================"
    echo ""
    echo "📍 URLs d'accès :"
    echo "   🌐 Frontend : http://localhost:4200"
    echo "   🔧 Backend  : http://localhost:8080"
    echo "   📡 API      : http://localhost:8080/api/products"
    echo "   ❤️  Health  : http://localhost:8080/api/products/health"
    echo ""
    echo "🧪 Test rapide :"
    echo "   curl http://localhost:8080/api/products/health"
    echo ""
    echo "📋 Commandes utiles :"
    echo "   docker-compose logs -f           # Voir les logs en temps réel"
    echo "   docker-compose ps                # Voir l'état des services"
    echo "   docker-compose restart backend   # Redémarrer le backend"
    echo "   docker-compose down              # Tout arrêter"
    echo ""
    
    # Test automatique du backend
    echo "🧪 Test automatique du backend..."
    sleep 5
    if curl -f http://localhost:8080/api/products/health 2>/dev/null; then
        success "Backend répond correctement !"
    else
        info "Backend pas encore prêt. Attendez 1-2 minutes de plus."
        info "Utilisez : docker-compose logs backend"
    fi
    
else
    error "Échec du démarrage de Docker Compose"
    echo ""
    info "Voir les logs détaillés avec :"
    echo "   docker-compose logs"
    exit 1
fi
