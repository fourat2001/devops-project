/**
 * ========================================
 * PIPELINE CI/CD JENKINS - VERSION VALIDATION
 * ========================================
 * Ce pipeline automatise le processus de build, test et déploiement
 * 
 * Étapes :
 * 1. Checkout : Récupération du code depuis Git
 * 2. Build Backend : Compilation du backend Spring Boot
 * 3. Run Tests : Exécution des tests unitaires
 * 4. Build Docker Images : Construction des images Docker
 * 5. Push to DockerHub : Publication sur DockerHub (optionnel, skippé si pas de credentials)
 * 6. Deploy : Déploiement avec Docker Compose
 */

pipeline {
    // Agent : où le pipeline sera exécuté
    // "any" signifie que Jenkins choisira n'importe quel agent disponible
    agent any
    
    // ========================================
    // VARIABLES D'ENVIRONNEMENT
    // ========================================
    environment {
        // Nom des images Docker
        DOCKER_HUB_USERNAME = 'fourat2001'
        BACKEND_IMAGE = "${DOCKER_HUB_USERNAME}/devops-backend"
        FRONTEND_IMAGE = "${DOCKER_HUB_USERNAME}/devops-frontend"
        
        // Tag de l'image
        IMAGE_TAG = "latest"
        
        // Variable pour activer/désactiver le push DockerHub
        PUSH_TO_DOCKERHUB = 'false'
    }
    
    // ========================================
    // STAGES (ÉTAPES DU PIPELINE)
    // ========================================
    stages {
        
        // ------------------------------------
        // STAGE 1 : Checkout du code
        // ------------------------------------
        stage('Checkout Code') {
            steps {
                echo '📥 Récupération du code depuis GitHub...'
                
                // Checkout du code depuis le repository Git
                // SCM = Source Code Management
                checkout scm
                
                echo '✅ Code récupéré avec succès'
            }
        }
        
        // ------------------------------------
        // STAGE 2 : Build Backend avec Maven
        // ------------------------------------
        stage('Build Backend') {
            steps {
                echo '🔨 Compilation du backend Spring Boot...'
                
                // dir() : change le répertoire de travail vers backend
                dir('backend') {
                    // mvn clean : supprime les anciens fichiers compilés
                    // mvn package : compile le code et crée le fichier JAR
                    // -DskipTests : skip les tests ici (ils sont dans un stage séparé)
                    sh 'mvn clean package -DskipTests'
                }
                
                echo '✅ Build Maven terminé avec succès'
            }
        }
        
        // ------------------------------------
        // STAGE 3 : Exécution des tests
        // ------------------------------------
        stage('Run Tests') {
            steps {
                echo '🧪 Exécution des tests unitaires...'
                
                dir('backend') {
                    // mvn test : exécute tous les tests JUnit
                    // Si un test échoue, le pipeline s'arrête ici
                    sh 'mvn test'
                }
                
                echo '✅ Tests exécutés avec succès'
            }
        }
        
        // ------------------------------------
        // STAGE 4 : Build Docker Images
        // ------------------------------------
        stage('Build Docker Images') {
            steps {
                echo '🐳 Construction des images Docker...'
                
                script {
                    // Construit l'image Docker du backend
                    // -t : tag de l'image (nom:version)
                    // ./backend : chemin du Dockerfile
                    sh "docker build -t ${BACKEND_IMAGE}:${IMAGE_TAG} ./backend"
                    
                    // Construit l'image Docker du frontend
                    sh "docker build -t ${FRONTEND_IMAGE}:${IMAGE_TAG} ./frontend"
                }
                
                echo '✅ Images Docker construites'
            }
        }
        
        // ------------------------------------
        // STAGE 5 : Push vers DockerHub (optionnel)
        // ------------------------------------
        stage('Push to DockerHub') {
            // Ce stage ne s'exécute que si PUSH_TO_DOCKERHUB = 'true'
            when {
                expression { env.PUSH_TO_DOCKERHUB == 'true' }
            }
            steps {
                echo '📤 Publication des images sur DockerHub...'
                
                script {
                    // Connexion à DockerHub avec les credentials
                    docker.withRegistry('https://registry.hub.docker.com', 'dockerhub-credentials') {
                        // Push des images
                        sh "docker push ${BACKEND_IMAGE}:${IMAGE_TAG}"
                        sh "docker push ${FRONTEND_IMAGE}:${IMAGE_TAG}"
                    }
                }
                
                echo '✅ Images publiées sur DockerHub'
            }
        }
        
        // ------------------------------------
        // STAGE 6 : Déploiement avec Docker Compose
        // ------------------------------------
        stage('Deploy with Docker Compose') {
            steps {
                echo '🚀 Déploiement avec Docker Compose...'
                
                script {
                    // Arrête les anciens conteneurs (|| true = continue même si échec)
                    sh 'docker-compose down || true'
                    
                    // Démarre les services
                    // -d : mode détaché (arrière-plan)
                    sh 'docker-compose up -d'
                    
                    // Affiche l'état des conteneurs
                    echo '📊 État des conteneurs :'
                    sh 'docker-compose ps'
                }
                
                echo '✅ Déploiement terminé avec succès'
            }
        }
    }
    
    // ========================================
    // POST ACTIONS
    // ========================================
    post {
        // En cas de succès
        success {
            echo '✅ Pipeline exécuté avec succès !'
            echo '📍 Application accessible sur :'
            echo '   - Frontend : http://localhost:4200'
            echo '   - Backend : http://localhost:8081'
        }
        
        // En cas d'échec
        failure {
            echo '❌ Le pipeline a échoué.'
            echo '🔍 Vérifiez les logs ci-dessus pour identifier l\'erreur.'
        }
        
        // Toujours exécuté
        always {
            echo '🧹 Nettoyage des ressources...'
            // Supprime les images et conteneurs non utilisés
            sh 'docker system prune -f || true'
        }
    }
}

/**
 * ========================================
 * EXPLICATIONS POUR LA VALIDATION
 * ========================================
 * 
 * VOCABULAIRE GROOVY :
 * - pipeline : Bloc principal définissant le pipeline
 * - agent any : Exécute sur n'importe quel agent Jenkins
 * - environment : Variables d'environnement globales
 * - stages : Contient toutes les étapes du pipeline
 * - stage : Une étape logique (Build, Test, Deploy)
 * - steps : Actions concrètes à exécuter
 * - sh : Exécute une commande shell Linux
 * - script : Bloc pour du code Groovy avancé
 * - dir() : Change le répertoire de travail
 * - when : Condition d'exécution d'un stage
 * - post : Actions après le pipeline (success/failure/always)
 * 
 * POURQUOI 6 STAGES ?
 * 1. Checkout : Récupère le code depuis GitHub
 * 2. Build : Compile le backend avec Maven
 * 3. Tests : Vérifie que le code fonctionne
 * 4. Docker Build : Crée les images Docker
 * 5. Push : Publie sur DockerHub (optionnel)
 * 6. Deploy : Lance l'application avec docker-compose
 * 
 * CI/CD :
 * - CI (Continuous Integration) : Stages 1-4
 * - CD (Continuous Deployment) : Stages 5-6
 */
