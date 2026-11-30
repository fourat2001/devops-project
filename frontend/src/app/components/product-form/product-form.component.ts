/**
 * Composant pour créer un nouveau produit
 */
import { Component, EventEmitter, Output } from '@angular/core';
import { Product } from '../../models/product.model';
import { ProductService } from '../../services/product.service';

@Component({
  selector: 'app-product-form',
  templateUrl: './product-form.component.html',
  styleUrls: ['./product-form.component.css']
})
export class ProductFormComponent {
  /**
   * Modèle du produit lié au formulaire
   */
  product: Product = {
    name: '',
    description: '',
    price: 0,
    stock: 0
  };

  /**
   * Message de succès
   */
  successMessage: string = '';

  /**
   * Message d'erreur
   */
  errorMessage: string = '';

  /**
   * EventEmitter pour notifier le composant parent quand un produit est sauvegardé
   * @Output : permet au composant parent d'écouter cet événement
   */
  @Output() productSaved = new EventEmitter<void>();

  constructor(private productService: ProductService) { }

  /**
   * Soumet le formulaire pour créer un produit
   */
  onSubmit(): void {
    // Réinitialise les messages
    this.successMessage = '';
    this.errorMessage = '';

    // Validation simple côté client
    if (!this.product.name || this.product.price <= 0) {
      this.errorMessage = 'Veuillez remplir tous les champs obligatoires';
      return;
    }

    // Appel au service pour créer le produit
    this.productService.createProduct(this.product).subscribe({
      next: (createdProduct) => {
        console.log('✅ Produit créé:', createdProduct);
        this.successMessage = `Produit "${createdProduct.name}" créé avec succès !`;
        
        // Réinitialise le formulaire
        this.resetForm();
        
        // Émet un événement pour que le composant parent recharge la liste
        this.productSaved.emit();

        // Efface le message de succès après 3 secondes
        setTimeout(() => {
          this.successMessage = '';
        }, 3000);
      },
      error: (error) => {
        console.error('❌ Erreur lors de la création:', error);
        this.errorMessage = 'Erreur lors de la création du produit. Vérifiez les données.';
      }
    });
  }

  /**
   * Réinitialise le formulaire
   */
  resetForm(): void {
    this.product = {
      name: '',
      description: '',
      price: 0,
      stock: 0
    };
  }
}
