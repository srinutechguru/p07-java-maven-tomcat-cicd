package com.srinutechguru;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/health")
public class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String env = System.getenv().getOrDefault("APP_ENV", "dev");
        resp.setContentType("application/json; charset=UTF-8");
        resp.setStatus(HttpServletResponse.SC_OK);
        resp.getWriter().write(
            String.format(
                "{\"status\":\"UP\",\"service\":\"srinutechguru-p07-java-webapp\",\"environment\":\"%s\"}",
                env
            )
        );
    }
}



