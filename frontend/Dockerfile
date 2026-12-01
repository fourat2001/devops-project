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
  <title>DevOps Project - Gestion Produits</title>\
  <meta name="viewport" content="width=device-width, initial-scale=1">\
  <style>\
    * { margin: 0; padding: 0; box-sizing: border-box; }\
    body { font-family: "Segoe UI", Arial, sans-serif; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); min-height: 100vh; padding: 20px; }\
    .container { max-width: 1200px; margin: 0 auto; background: white; border-radius: 10px; padding: 30px; box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3); }\
    h1 { color: #667eea; text-align: center; margin-bottom: 30px; font-size: 2.5em; }\
    .form-section { background: #f8f9fa; padding: 25px; border-radius: 8px; margin-bottom: 30px; }\
    .form-section h2 { color: #667eea; margin-bottom: 20px; }\
    .form-group { margin-bottom: 15px; }\
    .form-group label { display: block; font-weight: bold; margin-bottom: 5px; color: #333; }\
    input, textarea { width: 100%; padding: 10px; border: 2px solid #ddd; border-radius: 5px; font-size: 16px; }\
    input:focus, textarea:focus { outline: none; border-color: #667eea; }\
    .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }\
    button { background: #667eea; color: white; border: none; padding: 12px 24px; border-radius: 5px; cursor: pointer; font-size: 16px; transition: all 0.3s; }\
    button:hover { background: #5568d3; transform: translateY(-2px); box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4); }\
    .btn-success { background: #2ecc71; }\
    .btn-success:hover { background: #27ae60; }\
    .btn-danger { background: #e74c3c; padding: 8px 16px; }\
    .btn-danger:hover { background: #c0392b; }\
    .products-section { margin-top: 40px; }\
    .products-section h2 { color: #667eea; margin-bottom: 20px; }\
    table { width: 100%; border-collapse: collapse; margin-top: 20px; }\
    table th, table td { padding: 15px; text-align: left; border-bottom: 1px solid #ddd; }\
    table th { background-color: #667eea; color: white; font-weight: bold; }\
    table tr:hover { background-color: #f5f5f5; }\
    .alert { padding: 15px; margin-bottom: 20px; border-radius: 5px; }\
    .alert-success { background-color: #d4edda; color: #155724; border: 1px solid #c3e6cb; }\
    .alert-error { background-color: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }\
    .loading { text-align: center; padding: 20px; color: #667eea; }\
    .empty { text-align: center; padding: 30px; color: #666; }\
  </style>\
</head>\
<body>\
  <div class="container">\
    <h1>📦 Gestion de Produits - DevOps Project</h1>\
    <div id="message"></div>\
    <div class="form-section">\
      <h2>➕ Ajouter un Produit</h2>\
      <form id="productForm">\
        <div class="form-group">\
          <label for="name">Nom du produit *</label>\
          <input type="text" id="name" required placeholder="Ex: Laptop Dell">\
        </div>\
        <div class="form-group">\
          <label for="description">Description</label>\
          <textarea id="description" rows="3" placeholder="Description du produit"></textarea>\
        </div>\
        <div class="form-row">\
          <div class="form-group">\
            <label for="price">Prix (€) *</label>\
            <input type="number" id="price" step="0.01" required placeholder="0.00">\
          </div>\
          <div class="form-group">\
            <label for="stock">Stock *</label>\
            <input type="number" id="stock" required placeholder="0">\
          </div>\
        </div>\
        <button type="submit" class="btn-success">💾 Créer le Produit</button>\
      </form>\
    </div>\
    <div class="products-section">\
      <h2>📋 Liste des Produits</h2>\
      <div id="productsContainer">\
        <div class="loading">⏳ Chargement des produits...</div>\
      </div>\
    </div>\
  </div>\
  <script>\
    const API_URL = "http://localhost:8081/api/products";\
    function showMessage(message, type) {\
      const msgDiv = document.getElementById("message");\
      msgDiv.innerHTML = `<div class="alert alert-${type}">${message}</div>`;\
      setTimeout(() => { msgDiv.innerHTML = ""; }, 3000);\
    }\
    async function loadProducts() {\
      try {\
        const response = await fetch(API_URL);\
        const products = await response.json();\
        const container = document.getElementById("productsContainer");\
        if (products.length === 0) {\
          container.innerHTML = "<div class=\"empty\">Aucun produit. Créez-en un ci-dessus ! 👆</div>";\
        } else {\
          let html = "<table><thead><tr><th>ID</th><th>Nom</th><th>Description</th><th>Prix</th><th>Stock</th><th>Actions</th></tr></thead><tbody>";\
          products.forEach(p => {\
            html += `<tr>\
              <td>${p.id}</td>\
              <td>${p.name}</td>\
              <td>${p.description || "N/A"}</td>\
              <td>${p.price.toFixed(2)} €</td>\
              <td style="color:${p.stock < 10 ? "red" : "green"}">${p.stock}</td>\
              <td><button class="btn-danger" onclick="deleteProduct(${p.id})">🗑️ Supprimer</button></td>\
            </tr>`;\
          });\
          html += "</tbody></table><div style=\"margin-top:20px;text-align:center;color:#666\">Total : " + products.length + " produit(s)</div>";\
          container.innerHTML = html;\
        }\
      } catch (error) {\
        document.getElementById("productsContainer").innerHTML = `<div class="alert alert-error">❌ Erreur : ${error.message}<br>Vérifiez que le backend est démarré sur le port 8081</div>`;\
      }\
    }\
    document.getElementById("productForm").addEventListener("submit", async (e) => {\
      e.preventDefault();\
      const product = {\
        name: document.getElementById("name").value,\
        description: document.getElementById("description").value,\
        price: parseFloat(document.getElementById("price").value),\
        stock: parseInt(document.getElementById("stock").value)\
      };\
      try {\
        const response = await fetch(API_URL, {\
          method: "POST",\
          headers: { "Content-Type": "application/json" },\
          body: JSON.stringify(product)\
        });\
        if (response.ok) {\
          showMessage(`✅ Produit "${product.name}" créé avec succès !`, "success");\
          document.getElementById("productForm").reset();\
          loadProducts();\
        } else {\
          showMessage("❌ Erreur lors de la création du produit", "error");\
        }\
      } catch (error) {\
        showMessage(`❌ Erreur : ${error.message}`, "error");\
      }\
    });\
    async function deleteProduct(id) {\
      if (!confirm("Êtes-vous sûr de vouloir supprimer ce produit ?")) return;\
      try {\
        const response = await fetch(`${API_URL}/${id}`, { method: "DELETE" });\
        if (response.ok) {\
          showMessage("✅ Produit supprimé avec succès !", "success");\
          loadProducts();\
        } else {\
          showMessage("❌ Erreur lors de la suppression", "error");\
        }\
      } catch (error) {\
        showMessage(`❌ Erreur : ${error.message}`, "error");\
      }\
    }\
    loadProducts();\
  </script>\
</body>\
</html>' > /usr/share/nginx/html/index.html

# Copie la configuration Nginx
COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
