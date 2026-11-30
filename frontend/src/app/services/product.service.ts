/**
 * Service pour gérer les opérations CRUD sur les produits
 * Ce service communique avec l'API backend
 */
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { Product } from '../models/product.model';
import { environment } from '../../environments/environment';

/**
 * @Injectable : Marque cette classe comme service injectable
 * providedIn: 'root' signifie que ce service est un singleton
 * disponible dans toute l'application
 */
@Injectable({
  providedIn: 'root'
})
export class ProductService {
  /**
   * URL de base de l'API backend
   * Définie dans environment.ts pour faciliter le changement entre dev/prod
   */
  private apiUrl = `${environment.apiUrl}/products`;

  /**
   * Injection du service HttpClient pour faire des requêtes HTTP
   */
  constructor(private http: HttpClient) { }

  /**
   * Récupère tous les produits
   * @returns Observable<Product[]> : flux asynchrone contenant la liste des produits
   */
  getAllProducts(): Observable<Product[]> {
    return this.http.get<Product[]>(this.apiUrl);
  }

  /**
   * Récupère un produit par son ID
   * @param id : identifiant du produit
   * @returns Observable<Product> : flux asynchrone contenant le produit
   */
  getProductById(id: number): Observable<Product> {
    return this.http.get<Product>(`${this.apiUrl}/${id}`);
  }

  /**
   * Crée un nouveau produit
   * @param product : données du produit à créer
   * @returns Observable<Product> : flux asynchrone contenant le produit créé
   */
  createProduct(product: Product): Observable<Product> {
    return this.http.post<Product>(this.apiUrl, product);
  }

  /**
   * Met à jour un produit existant
   * @param id : identifiant du produit
   * @param product : nouvelles données du produit
   * @returns Observable<Product> : flux asynchrone contenant le produit mis à jour
   */
  updateProduct(id: number, product: Product): Observable<Product> {
    return this.http.put<Product>(`${this.apiUrl}/${id}`, product);
  }

  /**
   * Supprime un produit
   * @param id : identifiant du produit à supprimer
   * @returns Observable<void> : flux asynchrone sans données
   */
  deleteProduct(id: number): Observable<void> {
    return this.http.delete<void>(`${this.apiUrl}/${id}`);
  }

  /**
   * Recherche des produits par nom
   * @param name : terme de recherche
   * @returns Observable<Product[]> : flux asynchrone contenant les produits trouvés
   */
  searchProducts(name: string): Observable<Product[]> {
    return this.http.get<Product[]>(`${this.apiUrl}/search?name=${name}`);
  }
}
