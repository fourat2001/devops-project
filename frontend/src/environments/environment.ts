/**
 * Configuration de l'environnement de développement
 * Ce fichier contient les variables spécifiques à l'environnement local
 */
export const environment = {
  production: false,
  // URL de l'API backend
  // En développement local : http://localhost:8080/api
  // Dans Docker : http://backend:8080/api (utilise le nom du service Docker)
  apiUrl: 'http://localhost:8080/api'
};
