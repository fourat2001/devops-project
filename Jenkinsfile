/**
 * ========================================
 * PIPELINE CI/CD JENKINS
 * ========================================
 * Ce pipeline automatise le processus de build, test, analyse et déploiement
 * 
 * Étapes :
 * 1. Checkout : Récupération du code depuis Git
 * 2. Maven Build : Compilation et tests du backend
 * 3. SonarQube Analysis : Analyse de la qualité du code
 * 4. Build Docker Image : Construction de l'image Docker
 * 5. Push to DockerHub : Publication sur DockerHub
 * 6. Docker Compose Deploy : Déploiement des conteneurs
 */

pipeline {
    // Agent : où le pipeline sera exécuté
    // "any" signifie que Jenkins choisira n'importe quel agent disponible
    agent any
    
    // ========================================
    // VARIABLES D'ENVIRONNEMENT
    // ========================================
    environment {
        // Nom des images Docker (modifiez avec votre nom d'utilisateur DockerHub)
        DOCKER_IMAGE_BACKEND = 'votre-username/devops-backend'
        DOCKER_IMAGE_FRONTEND = 'votre-username/devops-frontend'
        
        // Tag de l'image (utilise le numéro de build Jenkins)
        IMAGE_TAG = "${BUILD_NUMBER}"
        
        // Credentials DockerHub stockés dans Jenkins
        // À créer dans Jenkins : Manage Jenkins > Credentials
        // Type : Username with password
        // ID : 'dockerhub-credentials'
        DOCKERHUB_CREDENTIALS = credentials('dockerhub-credentials')
        
        // Token SonarQube stocké dans Jenkins
        // À créer dans Jenkins : Manage Jenkins > Credentials
        // Type : Secret text
        // ID : 'sonarqube-token'
        SONAR_TOKEN = credentials('sonarqube-token')
        
        // URL du serveur SonarQube (modifiez selon votre configuration)
        SONAR_HOST_URL = 'http://localhost:9000'
    }
    
    // ========================================
    // STAGES (ÉTAPES DU PIPELINE)
    // ========================================
    stages {
        
        // ------------------------------------
        // STAGE 1 : Checkout du code
        // ------------------------------------
        stage('Checkout') {
            steps {
                // Affiche un message dans les logs
                echo '📥 Récupération du code depuis Git...'
                
                // Checkout du code depuis le repository Git configuré dans Jenkins
                // Jenkins configure automatiquement ce stage si le projet est lié à un repo Git
                checkout scm
                
                echo '✅ Code récupéré avec succès'
            }
        }
        
        // ------------------------------------
        // STAGE 2 : Build Maven
        // ------------------------------------
        stage('Maven Build') {
            steps {
                echo '🔨 Compilation du backend avec Maven...'
                
                // Change de répertoire vers backend et exécute Maven
                // dir() : change le répertoire de travail temporairement
                dir('backend') {
                    // Exécute la commande Maven
                    // clean : nettoie les anciens builds
                    // package : compile, teste et crée le JAR
                    // -DskipTests : optionnel, pour sauter les tests si nécessaire
                    sh 'mvn clean package'
                }
                
                echo '✅ Build Maven terminé avec succès'
            }
        }
        
        // ------------------------------------
        // STAGE 3 : Analyse SonarQube
        // ------------------------------------
        stage('SonarQube Analysis') {
            steps {
                echo '📊 Analyse de la qualité du code avec SonarQube...'
                
                dir('backend') {
                    // Exécute l'analyse SonarQube
                    // sonar:sonar : plugin Maven pour SonarQube
                    // -Dsonar.host.url : URL du serveur SonarQube
                    // -Dsonar.login : token d'authentification
                    // Utilisation de guillemets simples pour éviter l'interpolation des secrets par Groovy
                    sh '''
                        mvn sonar:sonar \
                        -Dsonar.host.url=${SONAR_HOST_URL} \
                        -Dsonar.login=${SONAR_TOKEN} \
                        -Dsonar.projectKey=devops-backend \
                        -Dsonar.projectName="DevOps Backend"
                    '''
                }
                
                echo '✅ Analyse SonarQube terminée'
            }
        }
        
        // ------------------------------------
        // STAGE 4 : Build Docker Image Backend
        // ------------------------------------
        stage('Build Docker Image Backend') {
            steps {
                echo '🐳 Construction de l\'image Docker du backend...'
                
                // Construit l'image Docker
                // -t : tag de l'image (nom:version)
                // . : contexte de build (répertoire courant)
                script {
                    dir('backend') {
                        sh "docker build -t ${DOCKER_IMAGE_BACKEND}:${IMAGE_TAG} ."
                        sh "docker tag ${DOCKER_IMAGE_BACKEND}:${IMAGE_TAG} ${DOCKER_IMAGE_BACKEND}:latest"
                    }
                }
                
                echo '✅ Image Docker backend construite'
            }
        }
        
        // ------------------------------------
        // STAGE 5 : Build Docker Image Frontend
        // ------------------------------------
        stage('Build Docker Image Frontend') {
            steps {
                echo '🐳 Construction de l\'image Docker du frontend...'
                
                script {
                    dir('frontend') {
                        sh "docker build -t ${DOCKER_IMAGE_FRONTEND}:${IMAGE_TAG} ."
                        sh "docker tag ${DOCKER_IMAGE_FRONTEND}:${IMAGE_TAG} ${DOCKER_IMAGE_FRONTEND}:latest"
                    }
                }
                
                echo '✅ Image Docker frontend construite'
            }
        }
        
        // ------------------------------------
        // STAGE 6 : Push vers DockerHub
        // ------------------------------------
        stage('Push to DockerHub') {
            steps {
                echo '📤 Publication des images sur DockerHub...'
                
                script {
                    // Connexion à DockerHub
                    // Utilisation de guillemets simples pour protéger les credentials
                    // $DOCKERHUB_CREDENTIALS_USR : username (automatiquement créé par Jenkins)
                    // $DOCKERHUB_CREDENTIALS_PSW : password (automatiquement créé par Jenkins)
                    sh 'echo $DOCKERHUB_CREDENTIALS_PSW | docker login -u $DOCKERHUB_CREDENTIALS_USR --password-stdin'
                    
                    // Push des images backend
                    sh "docker push ${DOCKER_IMAGE_BACKEND}:${IMAGE_TAG}"
                    sh "docker push ${DOCKER_IMAGE_BACKEND}:latest"
                    
                    // Push des images frontend
                    sh "docker push ${DOCKER_IMAGE_FRONTEND}:${IMAGE_TAG}"
                    sh "docker push ${DOCKER_IMAGE_FRONTEND}:latest"
                    
                    // Déconnexion de DockerHub (sécurité)
                    sh 'docker logout'
                }
                
                echo '✅ Images publiées sur DockerHub'
            }
        }
        
        // ------------------------------------
        // STAGE 7 : Déploiement avec Docker Compose
        // ------------------------------------
        stage('Docker Compose Deploy') {
            steps {
                echo '🚀 Déploiement avec Docker Compose...'
                
                script {
                    // Arrête et supprime les anciens conteneurs (si existants)
                    sh 'docker-compose down || true'
                    
                    // Démarre les services en mode détaché
                    // -d : mode détaché (en arrière-plan)
                    // --build : reconstruit les images si nécessaire
                    sh 'docker-compose up -d --build'
                    
                    // Affiche l'état des conteneurs
                    sh 'docker-compose ps'
                }
                
                echo '✅ Déploiement terminé avec succès'
            }
        }
    }
    
    // ========================================
    // POST ACTIONS
    // ========================================
    // Actions à exécuter après le pipeline, quel que soit le résultat
    post {
        // En cas de succès
        success {
            echo '🎉 Pipeline exécuté avec succès !'
            echo '📍 Application accessible sur :'
            echo '   - Frontend : http://localhost:4200'
            echo '   - Backend : http://localhost:8080'
        }
        
        // En cas d'échec
        failure {
            echo '❌ Le pipeline a échoué. Vérifiez les logs ci-dessus.'
        }
        
        // Toujours exécuté (nettoyage)
        always {
            echo '🧹 Nettoyage des ressources...'
            // Nettoie les images Docker non utilisées (optionnel)
            // sh 'docker system prune -f'
        }
    }
}

/**
 * ========================================
 * NOTES IMPORTANTES
 * ========================================
 * 
 * 1. PERMISSIONS DOCKER
 * L'utilisateur jenkins doit avoir accès à Docker :
 *   sudo usermod -aG docker jenkins
 *   sudo systemctl restart jenkins
 * 
 * 2. CREDENTIALS JENKINS
 * Créez les credentials suivants dans Jenkins :
 * - dockerhub-credentials : Username with password
 * - sonarqube-token : Secret text
 * 
 * 3. VARIABLES À MODIFIER
 * - DOCKER_IMAGE_BACKEND : remplacez par votre username DockerHub
 * - DOCKER_IMAGE_FRONTEND : remplacez par votre username DockerHub
 * - SONAR_HOST_URL : URL de votre serveur SonarQube
 * 
 * 4. TESTS
 * Pour tester le pipeline :
 * - Commitez et pushez ce Jenkinsfile dans votre repo Git
 * - Créez un projet Pipeline dans Jenkins
 * - Configurez le repo Git dans le projet
 * - Lancez "Build Now"
 * 
 * 5. SÉCURITÉ
 * - Utilisez toujours des guillemets simples pour les commandes avec secrets
 * - Ne jamais afficher les credentials dans les logs (echo)
 * - Toujours se déconnecter de DockerHub après le push
 */
