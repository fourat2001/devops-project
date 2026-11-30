#!/bin/bash

###############################################################################
# Script de test de l'API Backend
# Teste tous les endpoints de l'API REST
###############################################################################

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

API_URL="http://localhost:8080/api/products"

echo "========================================"
echo "🧪 Tests de l'API Backend"
echo "========================================"
echo ""

# Test 1 : Health Check
echo -e "${BLUE}Test 1 : Health Check${NC}"
response=$(curl -s -o /dev/null -w "%{http_code}" ${API_URL}/health)
if [ $response -eq 200 ]; then
    echo -e "${GREEN}✅ Health check OK (200)${NC}"
else
    echo -e "${RED}❌ Health check failed ($response)${NC}"
fi
echo ""

# Test 2 : Liste des produits (GET)
echo -e "${BLUE}Test 2 : GET /api/products${NC}"
response=$(curl -s -w "\n%{http_code}" ${API_URL})
http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | head -n-1)
if [ $http_code -eq 200 ]; then
    echo -e "${GREEN}✅ GET OK (200)${NC}"
    echo "Réponse : $body"
else
    echo -e "${RED}❌ GET failed ($http_code)${NC}"
fi
echo ""

# Test 3 : Créer un produit (POST)
echo -e "${BLUE}Test 3 : POST /api/products${NC}"
response=$(curl -s -w "\n%{http_code}" -X POST ${API_URL} \
    -H "Content-Type: application/json" \
    -d '{
        "name": "Test Product",
        "description": "Produit de test",
        "price": 99.99,
        "stock": 50
    }')
http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | head -n-1)
if [ $http_code -eq 201 ]; then
    echo -e "${GREEN}✅ POST OK (201)${NC}"
    echo "Produit créé : $body"
    # Extraire l'ID du produit créé
    PRODUCT_ID=$(echo "$body" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    echo "ID du produit : $PRODUCT_ID"
else
    echo -e "${RED}❌ POST failed ($http_code)${NC}"
fi
echo ""

# Test 4 : Récupérer un produit par ID (GET)
if [ ! -z "$PRODUCT_ID" ]; then
    echo -e "${BLUE}Test 4 : GET /api/products/$PRODUCT_ID${NC}"
    response=$(curl -s -w "\n%{http_code}" ${API_URL}/${PRODUCT_ID})
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n-1)
    if [ $http_code -eq 200 ]; then
        echo -e "${GREEN}✅ GET by ID OK (200)${NC}"
        echo "Produit : $body"
    else
        echo -e "${RED}❌ GET by ID failed ($http_code)${NC}"
    fi
    echo ""
fi

# Test 5 : Mettre à jour un produit (PUT)
if [ ! -z "$PRODUCT_ID" ]; then
    echo -e "${BLUE}Test 5 : PUT /api/products/$PRODUCT_ID${NC}"
    response=$(curl -s -w "\n%{http_code}" -X PUT ${API_URL}/${PRODUCT_ID} \
        -H "Content-Type: application/json" \
        -d '{
            "name": "Test Product Updated",
            "description": "Description mise à jour",
            "price": 79.99,
            "stock": 30
        }')
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n-1)
    if [ $http_code -eq 200 ]; then
        echo -e "${GREEN}✅ PUT OK (200)${NC}"
        echo "Produit mis à jour : $body"
    else
        echo -e "${RED}❌ PUT failed ($http_code)${NC}"
    fi
    echo ""
fi

# Test 6 : Rechercher des produits (GET avec paramètre)
echo -e "${BLUE}Test 6 : GET /api/products/search?name=Test${NC}"
response=$(curl -s -w "\n%{http_code}" "${API_URL}/search?name=Test")
http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | head -n-1)
if [ $http_code -eq 200 ]; then
    echo -e "${GREEN}✅ Search OK (200)${NC}"
    echo "Résultats : $body"
else
    echo -e "${RED}❌ Search failed ($http_code)${NC}"
fi
echo ""

# Test 7 : Supprimer un produit (DELETE)
if [ ! -z "$PRODUCT_ID" ]; then
    echo -e "${BLUE}Test 7 : DELETE /api/products/$PRODUCT_ID${NC}"
    response=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE ${API_URL}/${PRODUCT_ID})
    if [ $response -eq 204 ]; then
        echo -e "${GREEN}✅ DELETE OK (204)${NC}"
    else
        echo -e "${RED}❌ DELETE failed ($response)${NC}"
    fi
    echo ""
fi

echo "========================================"
echo "✅ Tests terminés"
echo "========================================"
