# Frontend Angular - DevOps Project

## 📋 Description

Application Angular 17 pour la gestion de produits. Interface simple et moderne pour interagir avec l'API backend.

## 🏗️ Structure du projet

```
frontend/
├── src/
│   ├── app/
│   │   ├── components/
│   │   │   ├── product-list/      # Liste des produits
│   │   │   └── product-form/      # Formulaire de création
│   │   ├── models/
│   │   │   └── product.model.ts   # Interface Product
│   │   ├── services/
│   │   │   └── product.service.ts # Service HTTP
│   │   ├── app.component.*        # Composant racine
│   │   └── app.module.ts          # Module principal
│   ├── environments/
│   │   └── environment.ts         # Configuration
│   ├── index.html                 # Page HTML principale
│   ├── main.ts                    # Point d'entrée
│   └── styles.css                 # Styles globaux
├── Dockerfile                     # Multi-stage build
├── nginx.conf                     # Configuration Nginx
├── package.json                   # Dépendances NPM
└── tsconfig.json                  # Configuration TypeScript
```

## 🚀 Installation et démarrage

### Prérequis
- Node.js 18+ 
- NPM 9+

### Installation des dépendances

```bash
npm install
```

### Démarrage en développement

```bash
npm start
# Accessible sur http://localhost:4200
```

### Compilation pour production

```bash
npm run build
# Les fichiers sont dans dist/devops-frontend/
```

## 🐳 Docker

### Construction de l'image

```bash
docker build -t devops-frontend .
```

### Exécution du conteneur

```bash
docker run -p 4200:80 devops-frontend
```

## 📝 Fonctionnalités

- ✅ Liste des produits avec actualisation en temps réel
- ✅ Création de nouveaux produits
- ✅ Suppression de produits
- ✅ Gestion d'erreurs
- ✅ Interface responsive
- ✅ Communication avec API REST

## 🔧 Configuration

### URL de l'API

Modifier dans `src/environments/environment.ts` :

```typescript
export const environment = {
  production: false,
  apiUrl: 'http://localhost:8080/api'
};
```

## 📦 Technologies utilisées

- **Angular 17** : Framework principal
- **TypeScript** : Langage
- **RxJS** : Programmation réactive
- **HttpClient** : Requêtes HTTP
- **FormsModule** : Formulaires
- **Nginx** : Serveur web (en production)

## 🎨 Composants

### ProductListComponent
Affiche la liste des produits et permet la suppression.

### ProductFormComponent
Formulaire de création de produits avec validation.

### ProductService
Service HTTP pour communiquer avec l'API backend.

## 🌐 Communication avec le Backend

Le frontend communique avec le backend via :
- **En développement** : http://localhost:8080/api
- **Dans Docker** : http://backend:8080/api (via Nginx proxy)

La configuration Nginx redirige automatiquement les requêtes `/api/*` vers le backend.
