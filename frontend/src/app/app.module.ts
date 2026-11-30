/**
 * Module racine de l'application Angular
 * Ce fichier configure les imports, déclarations et providers de l'application
 */
import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';
import { HttpClientModule } from '@angular/common/http';
import { FormsModule } from '@angular/forms';

import { AppComponent } from './app.component';
import { ProductListComponent } from './components/product-list/product-list.component';
import { ProductFormComponent } from './components/product-form/product-form.component';
import { ProductService } from './services/product.service';

/**
 * @NgModule : Décorateur qui marque une classe comme module Angular
 * et fournit les métadonnées de configuration
 */
@NgModule({
  /**
   * declarations : Liste des composants, directives et pipes
   * qui appartiennent à ce module
   */
  declarations: [
    AppComponent,
    ProductListComponent,
    ProductFormComponent
  ],
  /**
   * imports : Autres modules dont ce module a besoin
   * - BrowserModule : module nécessaire pour toute application Angular dans un navigateur
   * - HttpClientModule : pour faire des requêtes HTTP vers l'API backend
   * - FormsModule : pour utiliser ngModel et les formulaires template-driven
   */
  imports: [
    BrowserModule,
    HttpClientModule,
    FormsModule
  ],
  /**
   * providers : Services qui seront disponibles dans toute l'application
   * via l'injection de dépendances
   */
  providers: [
    ProductService
  ],
  /**
   * bootstrap : Le composant racine que Angular doit charger au démarrage
   */
  bootstrap: [AppComponent]
})
export class AppModule { }
