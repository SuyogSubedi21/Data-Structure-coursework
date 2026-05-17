package com.khajahub.controllers;

import com.khajahub.config.DBConfig;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        RequestDispatcher dispatcher = req.getRequestDispatcher("/WEB-INF/pages/register.jsp");
        dispatcher.forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String fullName     = req.getParameter("fullName");
        String userEmail    = req.getParameter("email");
        String userPassword = req.getParameter("password");

        if (isBlank(fullName) || isBlank(userEmail) || isBlank(userPassword)) {
            req.setAttribute("errorMessage", "All fields are required.");
            doGet(req, resp);
            return;
        }

        try (Connection conn = DBConfig.getConnection()) {
            // Check if email already exists
            try (PreparedStatement ps = conn.prepareStatement(
                     "SELECT id FROM users WHERE email = ?")) {
                ps.setString(1, userEmail.trim());
                if (ps.executeQuery().next()) {
                    req.setAttribute("errorMessage", "Email already exists.");
                    doGet(req, resp);
                    return;
                }
            }
            // Insert new user
            try (PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO users (full_name, email, password, role) VALUES (?, ?, ?, 'user')")) {
                ps.setString(1, fullName.trim());
                ps.setString(2, userEmail.trim());
                ps.setString(3, userPassword.trim());
                ps.executeUpdate();
            }
        } catch (SQLException e) {
            req.setAttribute("errorMessage", "Registration failed. Please try again.");
            doGet(req, resp);
            return;
        }

        req.setAttribute("successMessage", "Registration successful. Please login.");
        RequestDispatcher dispatcher = req.getRequestDispatcher("/WEB-INF/pages/login.jsp");
        dispatcher.forward(req, resp);
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
