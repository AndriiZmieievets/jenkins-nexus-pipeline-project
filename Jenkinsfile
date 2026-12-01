pipeline {
    agent any
    triggers {
        githubPush()
    }
    
    tools {
        maven 'Maven'
    }


    environment {
        SCANNER_HOME = tool 'sonar-scanner'
        APP_NAME = 'webpage-nexus-pipeline'
        RELEASE = '1.0'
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
                git branch: 'main',
                    url: 'https://github.com/AndriiZmieievets/jenkins-nexus-pipeline-project.git'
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
        

        stage ('SonarQube analysis') {
            steps {
                withSonarQubeEnv('SonarQube-server') {
                  sh 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:sonar'
            }
        }
        }                
              
        stage ('Quality Gate') {
            steps {
                script {
                    waitForQualityGate abortPipeline: true, credentialsId: 'sonarqube-token'
                }
            }
        }
            
            
        stage ('Artifact deploy to Nexus') {
            steps {
                sh 'mvn  deploy -DskipTests'
                
            }
        }

        stage('Trivy fs Scan') {
            steps {
                sh 'docker run --rm -v $PWD:/src aquasec/trivy fs /src --severity HIGH,CRITICAL --exit-code 1 > trivyfs.txt'
            }
    }
 
        stage('Docker Build image') {
            steps {
                script { 
                    docker.withRegistry('',DOCKER_PASS) {
                        docker_image = docker.build "${IMAGE_NAME}"
                    }
                    
                }
            }
        }

        

        stage('Trivy scan image') {
            steps {
                script {
                    sh "docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy image andriizmiieievets/webpage-nexus-pipeline:latest --scanners vuln --no-progress --exit-code 0 --severity HIGH,CRITICAL > trivyimage.txt"

             }
           }
        }


        stage('Docker push') {
            steps {
                script {
        docker.withRegistry('',DOCKER_PASS) {
                        docker_image.push("${IMAGE_TAG}")
                        docker_image.push('latest')
                    }
                }
            }
        }


                    
        stage('cleanup artifacts'){
            steps {
                script {
                    sh "docker rmi ${IMAGE_NAME}:${IMAGE_TAG}"
                    sh "docker rmi ${IMAGE_NAME}:latest"

                }
            }
        }



        stage('Kubernetes deployment'){
          steps {
            script {
              dir('Kubernetes') {
                kubeconfig(credentialsId: 'Kuber', serverUrl: '') {
                sh 'kubectl apply -f deployment.yaml'
                sh 'kubectl apply -f service.yaml'
                sh 'kubectl rollout restart deployment.apps/netflix-deployment'
                }
             }
          }
       }
    }
}
    post {
        always {
            emailext attachLog: true, 
                subject: "'${currentBuild.result}'",
                body: "Project: ${env.JOB_NAME}<br/>" +
                      "Build number: ${env.BUILD_NUMBER}<br/>" +
                      "URL: ${env.BUILD_URL}<br/>",
                to: 'autsuyu@gmail.com',
                attachmentsPattern: 'trivyfs.txt,trivyimage.txt'
            
        }
    }


}

        
    


