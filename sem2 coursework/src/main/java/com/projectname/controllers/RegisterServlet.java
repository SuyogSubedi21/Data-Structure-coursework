package com.projectname.controllers;

import com.projectname.model.UserModel;
import com.projectname.service.UserService;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

    private final UserService userService = new UserService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        RequestDispatcher dispatcher = req.getRequestDispatcher("/WEB-INF/pages/register.jsp");
        dispatcher.forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String fullName = req.getParameter("fullName");
        String userEmail = req.getParameter("email");
        String userPassword = req.getParameter("password");

        if (isBlank(fullName) || isBlank(userEmail) || isBlank(userPassword)) {
            req.setAttribute("errorMessage", "All fields are required.");
            doGet(req, resp);
            return;
        }

        if (userService.userExists(userEmail.trim())) {
            req.setAttribute("errorMessage", "Email already exists.");
            doGet(req, resp);
            return;
        }

        UserModel user = new UserModel(fullName.trim(), userEmail.trim(), userPassword.trim());
        boolean created = userService.register(user);

        if (!created) {
            req.setAttribute("errorMessage", "Something went wrong");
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
