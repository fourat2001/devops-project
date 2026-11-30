/**
 * Interface TypeScript représentant un produit
 * Cette interface correspond au modèle Product côté backend
 */
export interface Product {
  id?: number;              // Optionnel car non présent lors de la création
  name: string;
  description?: string;     // Optionnel
  price: number;
  stock: number;
  createdAt?: string;       // Optionnel, géré par le backend
  updatedAt?: string;       // Optionnel, géré par le backend
}
