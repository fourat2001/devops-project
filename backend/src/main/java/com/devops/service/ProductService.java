package com.devops.service;

import com.devops.model.Product;
import com.devops.repository.ProductRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

/**
 * Service métier pour la gestion des produits
 * @Service : indique que c'est un composant Spring de type service
 * Cette couche contient la logique métier et fait le lien entre le controller et le repository
 */
@Service
@Transactional  // Toutes les méthodes sont transactionnelles par défaut
public class ProductService {

    private final ProductRepository productRepository;

    /**
     * Injection de dépendances par constructeur (recommandée)
     * @Autowired est optionnel avec un seul constructeur depuis Spring 4.3
     */
    @Autowired
    public ProductService(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    /**
     * Récupérer tous les produits
     */
    public List<Product> getAllProducts() {
        return productRepository.findAll();
    }

    /**
     * Récupérer un produit par son ID
     */
    public Optional<Product> getProductById(Long id) {
        return productRepository.findById(id);
    }

    /**
     * Créer un nouveau produit
     */
    public Product createProduct(Product product) {
        // Validation métier supplémentaire si nécessaire
        if (product.getStock() == null) {
            product.setStock(0);
        }
        return productRepository.save(product);
    }

    /**
     * Mettre à jour un produit existant
     */
    public Product updateProduct(Long id, Product productDetails) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Produit non trouvé avec l'ID : " + id));

        // Mise à jour des champs
        product.setName(productDetails.getName());
        product.setDescription(productDetails.getDescription());
        product.setPrice(productDetails.getPrice());
        product.setStock(productDetails.getStock());

        return productRepository.save(product);
    }

    /**
     * Supprimer un produit
     */
    public void deleteProduct(Long id) {
        if (!productRepository.existsById(id)) {
            throw new RuntimeException("Produit non trouvé avec l'ID : " + id);
        }
        productRepository.deleteById(id);
    }

    /**
     * Rechercher des produits par nom
     */
    public List<Product> searchProductsByName(String name) {
        return productRepository.findByNameContainingIgnoreCase(name);
    }

    /**
     * Récupérer les produits en rupture de stock
     */
    public List<Product> getLowStockProducts(Integer threshold) {
        return productRepository.findByStockLessThan(threshold);
    }

    /**
     * Récupérer les produits dans une fourchette de prix
     */
    public List<Product> getProductsByPriceRange(Double minPrice, Double maxPrice) {
        return productRepository.findByPriceBetween(minPrice, maxPrice);
    }
}
