pipeline {
    agent any
    
    tools {
        maven 'maven'
    }


    environment {
        SCANNER_HOME = tool 'sonar-scanner'
        APP_NAME = 'webpage-nexus-pipeline'
        RELEASE = '1.0.0'
        DOCKER_USER = 'andriizmiieievets'
        DOCKER_PASS = 'dockerhub_token'
        IMAGE_NAME = "${DOCKER_USER}" + "/" + "${APP_NAME}"
        IMAGE_TAG = "${RELEASE}-${BUILD_NUMBER}"
    }
    stages {

        stage('clean workspace') {
            steps {
                cleanWs()
            }
        }
        
        stage('checkout from Git') {
            steps {
                git branch: 'main', url: 'https://github.com/AndriiZmieievets/jenkins-nexus-pipeline-project.git'
            }
        }
        stage('build') {
            steps {
                dir('webapp'){
                sh 'mvn package'
                }
            }
        }
        stage('test') {
            steps {
                dir('webapp'){
                sh 'mvn test'
                }
            }
        }

        stage ('SonarQube analysis') {
            steps {
                withSonarQubeEnv('SonarQube-server') {
                  dir('webapp'){
                  sh 'mvn -U clean install sonar:sonar'
                }
            }
        }
        }                
              
        stage ('Quality Gate') {
            steps {
                script {
                    waitForQualityGate abortPipeline: false, credentialsId: 'sonarqube-token'
                }
            }
        }
            
            
        stage ('Artifact deploy to Nexus') {
            steps {
                sh 'mvn  deploy -DskipTests'
            
            
                
                
            }
        }
    }
}
