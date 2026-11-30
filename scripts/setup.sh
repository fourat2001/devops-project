#!/bin/bash

###############################################################################
# Script de configuration automatique - Projet DevOps
# Ce script automatise l'installation et la configuration de l'environnement
###############################################################################

set -e  # Arrête le script en cas d'erreur

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonctions utilitaires
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

###############################################################################
# 1. Vérification de l'environnement
###############################################################################

check_environment() {
    print_info "Vérification de l'environnement..."
    
    # Vérifier l'OS
    if [[ "$OSTYPE" != "linux-gnu"* ]]; then
        print_warning "Ce script est conçu pour Linux/Ubuntu"
    fi
    
    # Vérifier les commandes nécessaires
    commands=("docker" "docker-compose" "git" "curl")
    for cmd in "${commands[@]}"; do
        if command -v $cmd &> /dev/null; then
            print_success "$cmd est installé"
        else
            print_error "$cmd n'est pas installé"
            MISSING_DEPS=true
        fi
    done
    
    if [ "$MISSING_DEPS" = true ]; then
        print_error "Des dépendances sont manquantes. Installez-les avant de continuer."
        exit 1
    fi
}

###############################################################################
# 2. Installation de Docker (si nécessaire)
###############################################################################

install_docker() {
    if command -v docker &> /dev/null; then
        print_success "Docker est déjà installé"
        docker --version
        return
    fi
    
    print_info "Installation de Docker..."
    
    # Mise à jour des paquets
    sudo apt-get update
    
    # Installation des dépendances
    sudo apt-get install -y \
        ca-certificates \
        curl \
        gnupg \
        lsb-release
    
    # Ajout de la clé GPG Docker
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
        sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    
    # Configuration du dépôt Docker
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | \
      sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Installation de Docker
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    
    print_success "Docker installé avec succès"
    docker --version
}

###############################################################################
# 3. Configuration des permissions Docker
###############################################################################

configure_docker_permissions() {
    print_info "Configuration des permissions Docker..."
    
    # Ajouter l'utilisateur actuel au groupe docker
    sudo usermod -aG docker $USER
    
    # Ajouter jenkins au groupe docker (si jenkins existe)
    if id "jenkins" &>/dev/null; then
        sudo usermod -aG docker jenkins
        print_success "Utilisateur jenkins ajouté au groupe docker"
    else
        print_warning "Utilisateur jenkins non trouvé"
    fi
    
    print_success "Permissions configurées"
    print_warning "Vous devez vous reconnecter pour que les changements prennent effet"
    print_info "Ou exécutez: newgrp docker"
}

###############################################################################
# 4. Test de Docker
###############################################################################

test_docker() {
    print_info "Test de Docker..."
    
    # Test avec hello-world
    if docker run hello-world &> /dev/null; then
        print_success "Docker fonctionne correctement"
    else
        print_error "Docker ne fonctionne pas correctement"
        print_info "Essayez: newgrp docker"
        exit 1
    fi
    
    # Nettoyer
    docker rm $(docker ps -aq --filter ancestor=hello-world) &> /dev/null || true
    docker rmi hello-world &> /dev/null || true
}

###############################################################################
# 5. Construction des images Docker
###############################################################################

build_images() {
    print_info "Construction des images Docker..."
    
    # Backend
    print_info "Construction de l'image backend..."
    cd backend
    docker build -t devops-backend:local .
    print_success "Image backend construite"
    cd ..
    
    # Frontend
    print_info "Construction de l'image frontend..."
    cd frontend
    docker build -t devops-frontend:local .
    print_success "Image frontend construite"
    cd ..
    
    print_success "Toutes les images sont construites"
}

###############################################################################
# 6. Démarrage avec Docker Compose
###############################################################################

start_services() {
    print_info "Démarrage des services avec Docker Compose..."
    
    # Arrêter les anciens conteneurs
    docker-compose down &> /dev/null || true
    
    # Démarrer les services
    docker-compose up -d
    
    print_success "Services démarrés"
    
    # Attendre que les services soient prêts
    print_info "Attente du démarrage des services (30 secondes)..."
    sleep 30
    
    # Vérifier l'état
    docker-compose ps
}

###############################################################################
# 7. Tests de santé
###############################################################################

health_checks() {
    print_info "Vérification de la santé des services..."
    
    # Test du backend
    if curl -f http://localhost:8080/api/products/health &> /dev/null; then
        print_success "Backend est opérationnel"
    else
        print_warning "Backend ne répond pas encore (peut nécessiter plus de temps)"
    fi
    
    # Test du frontend
    if curl -f http://localhost:4200 &> /dev/null; then
        print_success "Frontend est opérationnel"
    else
        print_warning "Frontend ne répond pas encore"
    fi
    
    # Test de MySQL
    if docker exec devops-db mysqladmin ping -h localhost -proot &> /dev/null; then
        print_success "MySQL est opérationnel"
    else
        print_warning "MySQL ne répond pas encore"
    fi
}

###############################################################################
# 8. Affichage des informations
###############################################################################

display_info() {
    echo ""
    echo "========================================"
    echo "🎉 Installation terminée !"
    echo "========================================"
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
    echo "   - État des services : docker-compose ps"
    echo ""
    echo "🧪 Tests :"
    echo "   curl http://localhost:8080/api/products/health"
    echo "   curl http://localhost:8080/api/products"
    echo ""
    echo "========================================"
}

###############################################################################
# Menu principal
###############################################################################

main() {
    echo "========================================"
    echo "🚀 Setup - Projet DevOps"
    echo "========================================"
    echo ""
    
    PS3="Choisissez une option: "
    options=(
        "Installation complète (Docker + Build + Start)"
        "Installer Docker uniquement"
        "Construire les images Docker"
        "Démarrer les services"
        "Arrêter les services"
        "Vérifier l'environnement"
        "Tests de santé"
        "Quitter"
    )
    
    select opt in "${options[@]}"
    do
        case $opt in
            "Installation complète (Docker + Build + Start)")
                check_environment
                install_docker
                configure_docker_permissions
                test_docker
                build_images
                start_services
                health_checks
                display_info
                break
                ;;
            "Installer Docker uniquement")
                install_docker
                configure_docker_permissions
                print_warning "Redémarrez votre session ou exécutez: newgrp docker"
                break
                ;;
            "Construire les images Docker")
                check_environment
                build_images
                break
                ;;
            "Démarrer les services")
                start_services
                health_checks
                display_info
                break
                ;;
            "Arrêter les services")
                print_info "Arrêt des services..."
                docker-compose down
                print_success "Services arrêtés"
                break
                ;;
            "Vérifier l'environnement")
                check_environment
                break
                ;;
            "Tests de santé")
                health_checks
                break
                ;;
            "Quitter")
                print_info "Au revoir !"
                exit 0
                ;;
            *) 
                print_error "Option invalide"
                ;;
        esac
    done
}

# Exécution du script
main
