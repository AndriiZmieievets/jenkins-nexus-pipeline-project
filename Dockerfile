FROM tomcat:10.1-jdk21
COPY target/andrey-webapp.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
