/**
 * Composant pour afficher la liste des produits
 */
import { Component, OnInit } from '@angular/core';
import { Product } from '../../models/product.model';
import { ProductService } from '../../services/product.service';

@Component({
  selector: 'app-product-list',
  templateUrl: './product-list.component.html',
  styleUrls: ['./product-list.component.css']
})
export class ProductListComponent implements OnInit {
  /**
   * Liste des produits à afficher
   */
  products: Product[] = [];

  /**
   * Indicateur de chargement
   */
  loading: boolean = false;

  /**
   * Message d'erreur éventuel
   */
  errorMessage: string = '';

  /**
   * Injection du service ProductService
   */
  constructor(private productService: ProductService) { }

  /**
   * Méthode du cycle de vie Angular
   * Appelée après l'initialisation du composant
   */
  ngOnInit(): void {
    this.loadProducts();
  }

  /**
   * Charge tous les produits depuis l'API
   * Méthode publique pour pouvoir être appelée depuis le composant parent
   */
  loadProducts(): void {
    this.loading = true;
    this.errorMessage = '';

    // subscribe() permet de s'abonner à l'Observable et de réagir aux données reçues
    this.productService.getAllProducts().subscribe({
      // next : callback appelé quand les données arrivent
      next: (data) => {
        this.products = data;
        this.loading = false;
        console.log('✅ Produits chargés:', data);
      },
      // error : callback appelé en cas d'erreur
      error: (error) => {
        console.error('❌ Erreur lors du chargement des produits:', error);
        this.errorMessage = 'Impossible de charger les produits. Vérifiez que le backend est démarré.';
        this.loading = false;
      }
    });
  }

  /**
   * Supprime un produit
   * @param id : identifiant du produit à supprimer
   */
  deleteProduct(id: number | undefined): void {
    if (!id) return;

    // Demande confirmation avant suppression
    if (confirm('Êtes-vous sûr de vouloir supprimer ce produit ?')) {
      this.productService.deleteProduct(id).subscribe({
        next: () => {
          console.log('✅ Produit supprimé');
          // Recharge la liste après suppression
          this.loadProducts();
        },
        error: (error) => {
          console.error('❌ Erreur lors de la suppression:', error);
          alert('Erreur lors de la suppression du produit');
        }
      });
    }
  }
}
