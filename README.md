simple NETFLIX style webpage
# Jenkins CI/CD Pipeline: Maven → Nexus → Docker → EKS

A simple Java web app (WAR on Tomcat) with an end-to-end CI/CD pipeline.
Uses **Sonatype Nexus** as the artifact repository instead of JFrog Artifactory.

## Pipeline flow

GitHub push → webhook → Jenkins:

1. **Checkout** the code from GitHub
2. **Build & test** with Maven (`mvn package`, `mvn test`)
3. **SonarQube** code analysis + quality gate
4. **Nexus**: `mvn deploy` publishes the WAR to a self-hosted Nexus repo
5. **Trivy filesystem scan**: the build fails on HIGH/CRITICAL findings
6. **Docker build** of a Tomcat image with the WAR
7. **Trivy image scan**
8. **Push** to Docker Hub (`<version>-<build>` and `latest` tags)
9. **Deploy to Amazon EKS** with `kubectl apply`
10. **Email notification** (Gmail SMTP) with the build log and Trivy reports attached

## Stack

| Area | Tools |
|------|-------|
| CI/CD | Jenkins (on AWS EC2), GitHub webhooks |
| Build | Maven, Java 21 |
| Code quality | SonarQube |
| Artifacts | Nexus Repository CE (Raspberry Pi + PostgreSQL) |
| Security | Trivy |
| Containers | Docker, Tomcat 10.1, Docker Hub |
| Orchestration | Kubernetes on Amazon EKS (eksctl) |
| Networking | Twingate (zero-trust access from EC2 to the home-lab Nexus) |

## Repo layout

├── src/main/webapp/   # web app source
├── Kubernetes/        # deployment.yaml, service.yaml
├── Dockerfile         # Tomcat image serving ROOT.war
├── Jenkinsfile        # pipeline definition
└── pom.xml            # Maven build + Nexus distributionManagement

## Run locally

mvn clean package
docker build -t webapp .
docker run -p 8888:8080 webapp   # open http://localhost:8888
