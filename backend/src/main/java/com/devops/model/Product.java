package com.devops.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * Entité Product représentant un produit dans la base de données
 * @Entity : indique que cette classe est une entité JPA
 * @Table : spécifie le nom de la table dans la base de données
 */
@Entity
@Table(name = "products")
@Data  // Lombok génère automatiquement getters, setters, toString, equals, hashCode
@NoArgsConstructor  // Constructeur sans arguments (requis par JPA)
@AllArgsConstructor  // Constructeur avec tous les arguments
public class Product {

    /**
     * Identifiant unique du produit
     * @Id : clé primaire
     * @GeneratedValue : valeur générée automatiquement (auto-incrémentation)
     */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    /**
     * Nom du produit
     * @NotBlank : validation, le nom ne peut pas être vide
     * @Column : configuration de la colonne (nullable=false signifie NOT NULL en SQL)
     */
    @NotBlank(message = "Le nom du produit est obligatoire")
    @Column(nullable = false)
    private String name;

    /**
     * Description du produit
     * @Column(length = 1000) : limite la longueur à 1000 caractères
     */
    @Column(length = 1000)
    private String description;

    /**
     * Prix du produit
     * @Positive : validation, le prix doit être positif
     */
    @Positive(message = "Le prix doit être positif")
    @Column(nullable = false)
    private Double price;

    /**
     * Quantité en stock
     */
    @Column(nullable = false)
    private Integer stock;

    /**
     * Date de création du produit
     * @Column(updatable = false) : cette colonne ne peut pas être mise à jour après création
     */
    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    /**
     * Date de dernière mise à jour
     */
    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    /**
     * Méthode appelée automatiquement avant la persistance de l'entité
     */
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    /**
     * Méthode appelée automatiquement avant la mise à jour de l'entité
     */
    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
