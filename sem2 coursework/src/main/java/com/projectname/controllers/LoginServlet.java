package com.projectname.controllers;

import com.projectname.model.UserModel;
import com.projectname.service.UserService;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final UserService userService = new UserService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        RequestDispatcher dispatcher = req.getRequestDispatcher("/WEB-INF/pages/login.jsp");
        dispatcher.forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String userEmail = req.getParameter("email");
        String userPassword = req.getParameter("password");

        if (isBlank(userEmail) || isBlank(userPassword)) {
            req.setAttribute("errorMessage", "Email and password are required.");
            doGet(req, resp);
            return;
        }

        UserModel user = userService.login(userEmail.trim(), userPassword.trim());

        if (user == null) {
            req.setAttribute("errorMessage", "Invalid credentials");
            doGet(req, resp);
            return;
        }

        HttpSession session = req.getSession(true);
        session.setAttribute("loggedInUser", user);
        resp.sendRedirect(req.getContextPath() + "/dashboard");
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
