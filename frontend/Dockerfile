# ===================================
# VERSION SIMPLIFIÉE - Frontend statique
# ===================================
# Pour ce projet de démonstration, on utilise une approche simplifiée
# sans compilation Angular complète

FROM nginx:alpine

# Copier tous les fichiers sources dans nginx
WORKDIR /usr/share/nginx/html

# Copier l'index.html et les fichiers
COPY src/index.html ./
COPY src/styles.css ./
COPY src/app ./app/
COPY src/environments ./environments/

# Créer un index.html simple qui affiche l'interface
RUN echo '<!DOCTYPE html>\
<html lang="fr">\
<head>\
  <meta charset="utf-8">\
  <title>DevOps Project - Frontend</title>\
  <meta name="viewport" content="width=device-width, initial-scale=1">\
  <style>\
    * { margin: 0; padding: 0; box-sizing: border-box; }\
    body { font-family: Arial, sans-serif; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); min-height: 100vh; padding: 20px; }\
    .container { max-width: 1200px; margin: 0 auto; background: white; border-radius: 10px; padding: 30px; box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3); }\
    h1 { color: #667eea; text-align: center; margin-bottom: 30px; }\
    .success { background: #d4edda; color: #155724; padding: 15px; border-radius: 5px; margin-bottom: 20px; }\
    .info { background: #d1ecf1; color: #0c5460; padding: 15px; border-radius: 5px; margin: 10px 0; }\
    .api-test { margin-top: 20px; }\
    button { background: #667eea; color: white; border: none; padding: 10px 20px; border-radius: 5px; cursor: pointer; margin: 5px; }\
    button:hover { background: #5568d3; }\
    #result { margin-top: 20px; padding: 15px; background: #f8f9fa; border-radius: 5px; }\
  </style>\
</head>\
<body>\
  <div class="container">\
    <h1>🎉 Projet DevOps - Frontend</h1>\
    <div class="success">\
      ✅ Le frontend Docker est démarré avec succès !\
    </div>\
    <div class="info">\
      📍 <strong>Backend API</strong> : http://localhost:8081/api/products\
    </div>\
    <div class="info">\
      📊 <strong>Test du backend</strong> :\
      <div class="api-test">\
        <button onclick="testBackend()">🧪 Tester le Backend</button>\
        <button onclick="listProducts()">📋 Lister les Produits</button>\
        <div id="result"></div>\
      </div>\
    </div>\
    <div class="info">\
      💡 <strong>Note</strong> : Cette version simplifiée démontre que Docker fonctionne correctement.\
      Pour le projet complet Angular, voir la documentation.\
    </div>\
  </div>\
  <script>\
    async function testBackend() {\
      const result = document.getElementById("result");\
      result.innerHTML = "⏳ Test en cours...";\
      try {\
        const response = await fetch("http://localhost:8081/api/products/health");\
        const data = await response.text();\
        result.innerHTML = `<strong>✅ Backend répond :</strong><br>${data}`;\
      } catch (error) {\
        result.innerHTML = `<strong>❌ Erreur :</strong><br>${error.message}<br><br>Vérifiez que le backend tourne sur le port 8081`;\
      }\
    }\
    async function listProducts() {\
      const result = document.getElementById("result");\
      result.innerHTML = "⏳ Chargement...";\
      try {\
        const response = await fetch("http://localhost:8081/api/products");\
        const data = await response.json();\
        result.innerHTML = `<strong>📋 Produits (${data.length}) :</strong><br><pre>${JSON.stringify(data, null, 2)}</pre>`;\
      } catch (error) {\
        result.innerHTML = `<strong>❌ Erreur :</strong><br>${error.message}`;\
      }\
    }\
  </script>\
</body>\
</html>' > /usr/share/nginx/html/index.html

# Copie la configuration Nginx
COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
