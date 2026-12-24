<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>SrinuTechGuru | Java Maven Tomcat CI/CD (p07)</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; background: #0f172a; color: #f8fafc; padding: 48px 20px; }
    .card { max-width: 680px; margin: auto; background: #1e293b; border-radius: 12px; padding: 32px; box-shadow: 0 10px 25px rgba(0,0,0,0.4); }
    h1 { color: #38bdf8; margin-top: 0; }
    .pill { display: inline-block; background: #0284c7; color: #fff; padding: 4px 12px; border-radius: 99px; font-size: 12px; }
    code { background: #0f172a; padding: 2px 6px; border-radius: 4px; color: #7dd3fc; }
  </style>
</head>
<body>
  <div class="card">
    <span class="pill">SrinuTechGuru Release Engineering</span>
    <h1>Java Maven + Tomcat CI/CD Pipeline</h1>
    <p>Built with JDK 17, Maven 3, SonarQube, Nexus 3, Trivy &amp; deployed to Tomcat (<code>:8088</code>) + KinD Kubernetes.</p>
    <p><strong>Environment:</strong> <code><%= System.getenv("APP_ENV") != null ? System.getenv("APP_ENV") : "dev" %></code></p>
    <p><strong>Server Time:</strong> <%= new java.util.Date() %></p>
  </div>
</body>
</html>
