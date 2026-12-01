#!/bin/bash

echo "============================================"
echo "🔪 TUE LES PORTS ET DÉMARRE"
echo "============================================"
echo ""

cd /home/fourat/devops-project || exit 1

# Arrêter docker-compose
echo "🛑 Arrêt de docker-compose..."
docker-compose down -v 2>/dev/null

echo ""

# Tuer les processus sur les ports
echo "🔪 Libération des ports..."

# Port 3306
sudo fuser -k 3306/tcp 2>/dev/null && echo "✅ Port 3306 libéré" || echo "ℹ️  Port 3306 déjà libre"

# Port 8080
sudo fuser -k 8080/tcp 2>/dev/null && echo "✅ Port 8080 libéré" || echo "ℹ️  Port 8080 déjà libre"

# Port 8081 (nouveau port backend)
sudo fuser -k 8081/tcp 2>/dev/null && echo "✅ Port 8081 libéré" || echo "ℹ️  Port 8081 déjà libre"

# Port 4200
sudo fuser -k 4200/tcp 2>/dev/null && echo "✅ Port 4200 libéré" || echo "ℹ️  Port 4200 déjà libre"

echo ""
echo "🚀 Démarrage de Docker Compose..."
echo ""

docker-compose up -d --build

echo ""
echo "⏱️  Attente de 60 secondes..."
sleep 60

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
echo "📍 URLs d'accès (NOUVEAU PORT BACKEND) :"
echo "   🌐 Frontend : http://localhost:4200"
echo "   🔧 Backend  : http://localhost:8081 (au lieu de 8080)"
echo "   📡 API      : http://localhost:8081/api/products"
echo ""
