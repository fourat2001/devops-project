/**
 * Composant racine de l'application
 */
import { Component } from '@angular/core';

/**
 * @Component : Décorateur qui définit un composant Angular
 * - selector : nom du tag HTML pour utiliser ce composant
 * - templateUrl : chemin vers le template HTML
 * - styleUrls : chemins vers les fichiers CSS du composant
 */
@Component({
  selector: 'app-root',
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css']
})
export class AppComponent {
  /**
   * Propriété affichée dans le template
   */
  title = 'Gestion de Produits - DevOps Project';
}
