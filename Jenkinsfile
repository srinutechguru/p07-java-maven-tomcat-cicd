pipeline {
  agent any

  tools {
    jdk   'jdk17'
    maven 'maven3'
  }

  options {
    buildDiscarder(logRotator(numToKeepStr: '10'))
    disableConcurrentBuilds()
    timestamps()
  }

  environment {
    DOCKERHUB_USER = 'srinutechguru'
    IMAGE_NAME     = "${DOCKERHUB_USER}/p07-java-webapp"
    IMAGE_TAG      = "v1.0.${BUILD_NUMBER}"
    SONAR_HOST     = 'http://localhost:9000'
    NEXUS_URL      = 'http://localhost:808/repository/maven-releases'
    TOMCAT_WEBAPPS = '/opt/homebrew/opt/tomcat/libexec/webapps'
    SLACK_CHANNEL  = '#srinutechguru-cicd'
  }

  stages {
    stage('1. Checkout') {
      steps {
        git branch: 'main',
            url: 'https://github.com/srinutechguru/p07-java-maven-tomcat-cicd.git'
      }
    }

    stage('2. Maven Build (WAR)') {
      steps {
        sh 'mvn -B clean package -DskipTests'
      }
    }

    stage('3. SonarQube SAST Scan') {
      steps {
        withCredentials([string(credentialsId: 'sonarqube-token', variable: 'SONAR_TOKEN')]) {
          sh """
            sonar-scanner \
              -Dsonar.host.url=${SONAR_HOST} \
              -Dsonar.token=\${SONAR_TOKEN} || true
          """
        }
      }
    }

    stage('4. Upload WAR to Nexus') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'nexus-creds', usernameVariable: 'NX_USER', passwordVariable: 'NX_PASS')]) {
          sh """
            curl -sf -u "\$NX_USER:\$NX_PASS" \
              --upload-file target/p07-java-webapp.war \
              ${NEXUS_URL}/com/srinutechguru/p07-java-webapp/${IMAGE_TAG}/p07-java-webapp-${IMAGE_TAG}.war || true
          """
        }
      }
    }

    stage('5. Path A: Deploy WAR to Local Tomcat (:8088)') {
      steps {
        sh "cp target/p07-java-webapp.war ${TOMCAT_WEBAPPS}/p07-java-webapp.war || true"
        sh 'brew services restart tomcat || true'
      }
    }

    stage('6. Path B: Build Docker Image (Tomcat 10.1)') {
      steps {
        sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest ."
      }
    }

    stage('7. Trivy Security Scan') {
      steps {
        sh "trivy image --severity HIGH,CRITICAL --exit-code 0 ${IMAGE_NAME}:${IMAGE_TAG}"
      }
    }

    stage('8. Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
          sh 'echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin'
          sh "docker push ${IMAGE_NAME}:${IMAGE_TAG} && docker push ${IMAGE_NAME}:latest"
        }
      }
    }

    stage('9. Deploy to dev') {
      steps {
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "kubectl create namespace p07-dev --dry-run=client -o yaml | kubectl apply -f -"
          sh "kubectl apply -k k8s/overlays/dev"
          sh "kubectl set image deployment/java-webapp java-webapp=${IMAGE_NAME}:${IMAGE_TAG} -n p07-dev"
          sh "kubectl rollout status deployment/java-webapp -n p07-dev --timeout=120s"
        }
      }
    }

    stage('10. Promote to qa') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to QA (p07-qa)?", ok: "Promote to QA"
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "kubectl create namespace p07-qa --dry-run=client -o yaml | kubectl apply -f -"
          sh "kubectl apply -k k8s/overlays/qa"
          sh "kubectl set image deployment/java-webapp java-webapp=${IMAGE_NAME}:${IMAGE_TAG} -n p07-qa"
          sh "kubectl rollout status deployment/java-webapp -n p07-qa --timeout=120s"
        }
      }
    }

    stage('11. Promote to perf') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to PERF (p07-perf)?", ok: "Promote to PERF"
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "kubectl create namespace p07-perf --dry-run=client -o yaml | kubectl apply -f -"
          sh "kubectl apply -k k8s/overlays/perf"
          sh "kubectl set image deployment/java-webapp java-webapp=${IMAGE_NAME}:${IMAGE_TAG} -n p07-perf"
          sh "kubectl rollout status deployment/java-webapp -n p07-perf --timeout=120s"
        }
      }
    }

    stage('12. Promote to uat') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to UAT (p07-uat)?", ok: "Promote to UAT"
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "kubectl create namespace p07-uat --dry-run=client -o yaml | kubectl apply -f -"
          sh "kubectl apply -k k8s/overlays/uat"
          sh "kubectl set image deployment/java-webapp java-webapp=${IMAGE_NAME}:${IMAGE_TAG} -n p07-uat"
          sh "kubectl rollout status deployment/java-webapp -n p07-uat --timeout=120s"
        }
      }
    }

    stage('13. Promote to pre-prod') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to PRE-PROD (p07-pre-prod)?", ok: "Promote to PRE-PROD"
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "kubectl create namespace p07-pre-prod --dry-run=client -o yaml | kubectl apply -f -"
          sh "kubectl apply -k k8s/overlays/pre-prod"
          sh "kubectl set image deployment/java-webapp java-webapp=${IMAGE_NAME}:${IMAGE_TAG} -n p07-pre-prod"
          sh "kubectl rollout status deployment/java-webapp -n p07-pre-prod --timeout=120s"
        }
      }
    }

    stage('14. Promote to prod') {
      steps {
        input message: "Approve FINAL promotion of ${IMAGE_TAG} to PROD (p07-prod)?", ok: "Deploy PROD"
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "kubectl create namespace p07-prod --dry-run=client -o yaml | kubectl apply -f -"
          sh "kubectl apply -k k8s/overlays/prod"
          sh "kubectl set image deployment/java-webapp java-webapp=${IMAGE_NAME}:${IMAGE_TAG} -n p07-prod"
          sh "kubectl rollout status deployment/java-webapp -n p07-prod --timeout=120s"
        }
      }
    }
  }

  post {
    success {
      withCredentials([string(credentialsId: 'slack-webhook-url', variable: 'SLACK_WEBHOOK')]) {
        sh """
          curl -sf -X POST -H 'Content-type: application/json' \
            --data '{"text":"✅ [SUCCESS] p07-java-webapp ${IMAGE_TAG} pipeline completed (#${BUILD_NUMBER})"}' \
            "\$SLACK_WEBHOOK" || true
        """
      }
    }
    failure {
      withCredentials([string(credentialsId: 'slack-webhook-url', variable: 'SLACK_WEBHOOK')]) {
        sh """
          curl -sf -X POST -H 'Content-type: application/json' \
            --data '{"text":"🚨 [FAILED] p07-java-webapp ${IMAGE_TAG} failed at build #${BUILD_NUMBER} — check Jenkins logs."}' \
            "\$SLACK_WEBHOOK" || true
        """
      }
    }
    always {
      cleanWs()
    }
  }
}
