pipeline {
    agent any
    
    tools {
        maven 'maven'
    }
    
    stages {
        stage('code') {
            steps {
                git url: ''
            }
        }
        stage('build') {
            steps {
                sh 'mvn clean package -DskipTests'
            }
        }
        stage('test') {
            steps {
                sh 'mvn test'
            }
        }
              
        stage('artifact upload') {
            steps {
                
            }
        }
    }
}
