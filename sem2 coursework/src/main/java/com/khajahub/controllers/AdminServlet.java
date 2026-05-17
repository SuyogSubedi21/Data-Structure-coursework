package com.khajahub.controllers;

import com.khajahub.config.DBConfig;
import com.khajahub.model.UserModel;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.*;

@WebServlet(name = "AdminServlet", urlPatterns = {"/admin"})
public class AdminServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        UserModel user = (UserModel) session.getAttribute("loggedInUser");
        if (!"admin".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        String action = req.getParameter("action");

        try (Connection conn = DBConfig.getConnection()) {

            if ("updateStatus".equals(action)) {
                int orderId = Integer.parseInt(req.getParameter("orderId"));
                String status = req.getParameter("status");
                try (PreparedStatement ps = conn.prepareStatement(
                         "UPDATE orders SET status = ? WHERE id = ?")) {
                    ps.setString(1, status);
                    ps.setInt(2, orderId);
                    ps.executeUpdate();
                }

            } else if ("toggleItem".equals(action)) {
                int itemId = Integer.parseInt(req.getParameter("itemId"));
                try (PreparedStatement ps = conn.prepareStatement(
                         "UPDATE menu_items SET available = 1 - available WHERE id = ?")) {
                    ps.setInt(1, itemId);
                    ps.executeUpdate();
                }

            } else if ("updateItem".equals(action)) {
                int itemId      = Integer.parseInt(req.getParameter("itemId"));
                String uName    = req.getParameter("name");
                String uDesc    = req.getParameter("description");
                String uCat     = req.getParameter("category");
                String uImg     = req.getParameter("imageUrl");
                String uPriceStr= req.getParameter("price");
                if (uName != null && !uName.trim().isEmpty() && uPriceStr != null) {
                    double uPrice = Double.parseDouble(uPriceStr);
                    try (PreparedStatement ps = conn.prepareStatement(
                             "UPDATE menu_items SET name=?, description=?, price=?, category=?, image_url=? WHERE id=?")) {
                        ps.setString(1, uName.trim());
                        ps.setString(2, uDesc != null ? uDesc.trim() : "");
                        ps.setDouble(3, uPrice);
                        ps.setString(4, uCat != null ? uCat : "Other");
                        ps.setString(5, uImg != null ? uImg.trim() : "");
                        ps.setInt(6, itemId);
                        ps.executeUpdate();
                    }
                }

            } else if ("addItem".equals(action)) {
                String name     = req.getParameter("name");
                String desc     = req.getParameter("description");
                String cat      = req.getParameter("category");
                String imgUrl   = req.getParameter("imageUrl");
                String priceStr = req.getParameter("price");
                if (name != null && !name.trim().isEmpty() && priceStr != null) {
                    double price = Double.parseDouble(priceStr);
                    try (PreparedStatement ps = conn.prepareStatement(
                             "INSERT INTO menu_items (name, description, price, category, image_url) VALUES (?,?,?,?,?)")) {
                        ps.setString(1, name.trim());
                        ps.setString(2, desc != null ? desc.trim() : "");
                        ps.setDouble(3, price);
                        ps.setString(4, cat != null ? cat : "Other");
                        ps.setString(5, imgUrl != null ? imgUrl.trim() : "");
                        ps.executeUpdate();
                    }
                }
            }

        } catch (SQLException | NumberFormatException ignored) {}

        resp.sendRedirect(req.getContextPath() + "/dashboard");
    }
}
