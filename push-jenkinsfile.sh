#!/bin/bash

echo "🔄 Push du Jenkinsfile corrigé vers GitHub..."

# Ajouter le Jenkinsfile
git add Jenkinsfile

# Commit
git commit -m "Fix: Jenkinsfile simplifié sans credentials pour validation"

# Push
git push origin main

echo "✅ Jenkinsfile poussé sur GitHub !"
echo ""
echo "🚀 PROCHAINE ÉTAPE :"
echo "1. Va sur Jenkins : http://localhost:8090"
echo "2. Clique sur ton projet : Fourat-PROJET_DEVOPS1"
echo "3. Clique sur 'Build Now'"
echo "4. Attends 3-5 minutes"
echo "5. Le build doit devenir BLEU ✅"
