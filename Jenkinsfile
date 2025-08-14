pipeline {
    agent any
    
    tools {
        maven 'Maven-3.9.5'
        jdk 'JDK-21'
    }
    
    environment {
        NEXUS_IQ_SERVER_URL = 'http://localhost:8070'
        NEXUS_IQ_USERNAME = 'admin'
        NEXUS_IQ_PASSWORD = 'admin123'
        NEXUS_IQ_APPLICATION_ID = 'nexus-pipeline-demo'
        NEXUS_REPO_URL = 'http://localhost:8081'
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo 'Stage 1: Checking out code from Git repository'
                checkout scm
            }
        }
        
        stage('Build') {
            steps {
                echo 'Stage 2: Building with Maven'
                sh 'mvn clean compile -B'
            }
        }
        
        stage('Unit Tests') {
            steps {
                echo 'Stage 3: Running unit tests'
                sh 'mvn test -B'
            }
        }
        
        stage('Nexus IQ Scan') {
            steps {
                script {
                    echo 'Stage 4: Running Nexus IQ security and license scan'
                    // Note: This step is currently disabled due to plugin availability
                    // To enable: ensure Nexus IQ Server is running and plugin is available
                    echo 'Nexus IQ scan skipped - plugin not available in public repositories'
                    // Uncomment the line below when Nexus IQ Server is available:
                    // sh 'mvn com.sonatype.clm:clm-maven-plugin:evaluate -Dclm.serverUrl=${NEXUS_IQ_SERVER_URL} -Dclm.username=${NEXUS_IQ_USERNAME} -Dclm.password=${NEXUS_IQ_PASSWORD} -Dclm.applicationId=${NEXUS_IQ_APPLICATION_ID} -Dclm.stage=build'
                }
            }
        }
        
        stage('Package') {
            steps {
                echo 'Stage 4.5: Packaging application'
                sh 'mvn package -B -DskipTests'
            }
        }
        
        stage('Publish to Nexus') {
            when {
                anyOf {
                    branch 'main'
                    branch 'master'
                    branch 'develop'
                }
            }
            steps {
                echo 'Stage 5: Publishing artifact to Nexus Repository'
                sh 'mvn deploy -B -DskipTests'
            }
        }
        
        stage('Deploy') {
            when {
                anyOf {
                    branch 'main'
                    branch 'master'
                }
            }
            steps {
                echo 'Stage 6: Deploying to production environment'
                echo 'Deployment logic would go here'
            }
        }
    }
    
    post {
        always {
            cleanWs()
        }
        success {
            echo 'Pipeline succeeded! 🎉'
        }
        failure {
            echo 'Pipeline failed! ❌'
        }
    }
}
