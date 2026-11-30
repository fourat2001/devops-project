/**
 * Point d'entrée principal de l'application Angular
 * Ce fichier bootstrap (démarre) l'application Angular
 */
import { platformBrowserDynamic } from '@angular/platform-browser-dynamic';
import { AppModule } from './app/app.module';

// Bootstrap du module principal de l'application
platformBrowserDynamic()
  .bootstrapModule(AppModule)
  .then(() => console.log('✅ Application Angular démarrée avec succès'))
  .catch(err => console.error('❌ Erreur au démarrage:', err));
