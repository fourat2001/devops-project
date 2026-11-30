# ⚡ Démarrage Rapide - 1 Commande

## 🚀 Lancer le projet en 1 commande

Ouvrez votre **terminal WSL Ubuntu** et exécutez :

```bash
cd /home/fourat/devops-project && bash start-project.sh
```

C'est tout ! Le script va automatiquement :
1. ✅ Pousser le code sur GitHub
2. ✅ Nettoyer les anciens conteneurs
3. ✅ Construire les images Docker
4. ✅ Démarrer tous les services

**⏱️ Durée : 10-15 minutes** (première fois)

---

## 🌐 Accès à l'application

Une fois terminé :

- **Frontend** : http://localhost:4200
- **Backend** : http://localhost:8080/api/products
- **Health Check** : http://localhost:8080/api/products/health

---

## 📋 Commandes utiles

```bash
# Voir les logs
docker-compose logs -f

# Voir l'état des services
docker-compose ps

# Arrêter tout
docker-compose down

# Redémarrer
docker-compose restart

# Reconstruire et redémarrer
docker-compose up -d --build
```

---

## 🆘 En cas de problème

### Le script demande des credentials GitHub

Utilisez votre Personal Access Token :
```bash
Username: fourat2001
Password: [VOTRE TOKEN GITHUB]
```

Créer un token : https://github.com/settings/tokens/new

### Docker ne fonctionne pas

Vérifiez que Docker Desktop est lancé sur Windows et que WSL est activé :
1. Ouvrir Docker Desktop
2. Settings → Resources → WSL Integration
3. Activer Ubuntu
4. Apply & Restart

### Les services ne démarrent pas

Voir les logs détaillés :
```bash
docker-compose logs backend
docker-compose logs frontend
docker-compose logs db
```

---

## ✅ Vérifier que tout fonctionne

```bash
# Vérifier l'état
docker-compose ps

# Résultat attendu :
# devops-db        Up (healthy)
# devops-backend   Up (healthy)
# devops-frontend  Up

# Tester le backend
curl http://localhost:8080/api/products/health

# Résultat attendu : "Backend API is running! ✅"
```

---

## 🎯 Prochaines étapes

Maintenant que le projet tourne :

1. **Testez l'application** dans votre navigateur
2. **Lisez GUIDE_VALIDATION.md** pour comprendre le code
3. **Configurez Jenkins** (voir ETAPES_VALIDATION.md)
4. **Préparez la validation** (voir FAQ.md)

---

Bon courage ! 🚀
