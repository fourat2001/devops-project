#!/bin/bash

echo "============================================"
echo "🔨 RECONSTRUCTION DU FRONTEND"
echo "============================================"
echo ""

cd /home/fourat/devops-project || exit 1

echo "🛑 Arrêt du frontend..."
docker-compose stop frontend

echo "🗑️  Suppression du conteneur..."
docker-compose rm -f frontend

echo "🔨 Reconstruction et redémarrage..."
docker-compose up -d --build frontend

echo ""
echo "⏱️  Attente de 10 secondes..."
sleep 10

echo ""
echo "============================================"
echo "✅ FRONTEND RECONSTRUIT !"
echo "============================================"
echo ""
echo "📍 Allez sur : http://localhost:4200"
echo ""
echo "Vous devriez voir une page avec :"
echo "  - Titre : Projet DevOps - Frontend"
echo "  - Bouton pour tester le backend"
echo "  - Bouton pour lister les produits"
echo ""
