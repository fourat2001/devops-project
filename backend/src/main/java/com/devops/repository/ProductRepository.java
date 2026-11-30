package com.devops.repository;

import com.devops.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Interface Repository pour l'entité Product
 * @Repository : indique que c'est un composant Spring de type repository
 * JpaRepository fournit automatiquement les opérations CRUD de base :
 * - save() : créer ou mettre à jour
 * - findById() : rechercher par ID
 * - findAll() : récupérer tous les produits
 * - deleteById() : supprimer par ID
 * - etc.
 */
@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {

    /**
     * Méthode de recherche personnalisée
     * Spring Data JPA génère automatiquement l'implémentation à partir du nom de la méthode
     * "findByNameContainingIgnoreCase" signifie :
     * - findBy : recherche
     * - Name : sur le champ "name"
     * - Containing : qui contient (LIKE %...%)
     * - IgnoreCase : insensible à la casse
     */
    List<Product> findByNameContainingIgnoreCase(String name);

    /**
     * Rechercher les produits avec un stock inférieur à un seuil
     */
    List<Product> findByStockLessThan(Integer stock);

    /**
     * Rechercher les produits dans une fourchette de prix
     */
    List<Product> findByPriceBetween(Double minPrice, Double maxPrice);
}
