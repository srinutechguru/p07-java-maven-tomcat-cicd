GitHub (srinutechguru/p07-java-maven-tomcat-cicd)
        │
        ▼
Jenkins (:8080) ──▶ mvn clean package (WAR) ──▶ SonarQube (:9000) ──▶ Nexus (:808)
        │
        ├──▶ Path A (Local Host/VM): Deploy WAR to Homebrew Tomcat (:8088)
        └──▶ Path B (Container/K8s): Multi-Stage Docker (Tomcat 10.1) → Trivy → Docker Hub → KinD (ArgoCD)



p07-java-maven-tomcat-cicd/
├── src/
│   └── main/
│       ├── java/com/srinutechguru/
│       │   └── HealthServlet.java
│       └── webapp/
│           ├── WEB-INF/
│           │   └── web.xml
│           └── index.jsp
├── k8s/
│   ├── base/
│   │   ├── kustomization.yaml
│   │   ├── namespace.yaml
│   │   └── app.yaml
│   └── overlays/
│       ├── dev/kustomization.yaml
│       ├── qa/kustomization.yaml
│       ├── perf/kustomization.yaml
│       ├── uat/kustomization.yaml
│       ├── pre-prod/kustomization.yaml
│       └── prod/kustomization.yaml
├── argocd/
│   └── applicationset.yaml
├── scripts/
│   ├── build-and-load.sh
│   ├── validate.sh
│   └── autofix.sh
├── docs/
│   ├── local_instructions_execution_validation.txt
│   ├── jenkins_instructions_execution_validation.txt
│   └── jenkins.gitops_instructions_execution_validation.txt
├── pom.xml
├── Dockerfile
├── sonar-project.properties
├── .env.example
├── .gitignore
├── .gitignore.example
├── Jenkinsfile
├── Jenkinsfile.gitops
└── README.md



# p07-java-maven-tomcat-cicd

Production-grade **Dual-Deployment Java Maven WAR + Tomcat 10.1 + Kubernetes GitOps Pipeline** built for **Method 1 (Mac mini + OrbStack + KinD `cka` cluster)**.

## Dual Deployment Paths
- **Path A (Local Host/VM):** Deploy `p07-java-webapp.war` to Homebrew Tomcat (`http://localhost:8088/p07-java-webapp`)
- **Path B (Container/K8s):** Multi-stage Tomcat 10.1 Docker image → Trivy CVE scan → Docker Hub (`srinutechguru/p07-java-webapp`) → Kustomize (`dev` → `prod`) → ArgoCD (`https://192.168.97.202/`)

## Quick Start
```bash
cp .env.example .env
chmod +x scripts/*.sh
./scripts/autofix.sh
./scripts/validate.sh
