
# Note: Removing default Tomcat webapps and copying the WAR as ROOT.war serves the app cleanly at / and /health inside Kubernetes—while local Homebrew Tomcat deploys it as p07-java-webapp.war at /p07-java-webapp.

# Stage 1: Build WAR with Maven
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -B clean package -DskipTests

# Stage 2: Tomcat 10.1 Runtime
FROM tomcat:10.1-jdk17-temurin
LABEL maintainer="srinutechguru@gmail.com"
LABEL org.opencontainers.image.source="https://github.com/srinutechguru/p07-java-maven-tomcat-cicd"

RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=builder /build/target/p07-java-webapp.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=3s \
  CMD curl -sf http://localhost:8080/health || exit 1

CMD ["catalina.sh", "run"]



