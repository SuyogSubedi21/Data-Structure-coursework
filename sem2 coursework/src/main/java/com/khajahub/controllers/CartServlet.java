package com.khajahub.controllers;

import com.khajahub.config.DBConfig;
import com.khajahub.model.CartItem;
import com.khajahub.model.UserModel;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.*;
import java.util.LinkedHashMap;
import java.util.Map;

@WebServlet(name = "CartServlet", urlPatterns = {"/cart"})
public class CartServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        @SuppressWarnings("unchecked")
        Map<Integer, CartItem> cart = (Map<Integer, CartItem>) session.getAttribute("cart");
        if (cart == null) {
            cart = new LinkedHashMap<>();
            session.setAttribute("cart", cart);
        }

        String action = req.getParameter("action");

        if ("add".equals(action)) {
            try {
                int itemId = Integer.parseInt(req.getParameter("itemId"));
                try (Connection conn = DBConfig.getConnection();
                     PreparedStatement ps = conn.prepareStatement(
                         "SELECT name, price FROM menu_items WHERE id = ? AND available = 1")) {
                    ps.setInt(1, itemId);
                    ResultSet rs = ps.executeQuery();
                    if (rs.next()) {
                        String name  = rs.getString("name");
                        double price = rs.getDouble("price");
                        if (cart.containsKey(itemId)) {
                            cart.get(itemId).setQuantity(cart.get(itemId).getQuantity() + 1);
                        } else {
                            cart.put(itemId, new CartItem(itemId, name, price));
                        }
                    }
                }
            } catch (NumberFormatException | SQLException ignored) {}

        } else if ("remove".equals(action)) {
            try {
                int itemId = Integer.parseInt(req.getParameter("itemId"));
                cart.remove(itemId);
            } catch (NumberFormatException ignored) {}

        } else if ("place".equals(action)) {
            if (!cart.isEmpty()) {
                UserModel user = (UserModel) session.getAttribute("loggedInUser");
                double total = cart.values().stream().mapToDouble(CartItem::getSubtotal).sum();
                try (Connection conn = DBConfig.getConnection()) {
                    conn.setAutoCommit(false);
                    int orderId = -1;
                    try (PreparedStatement ps = conn.prepareStatement(
                             "INSERT INTO orders (user_id, total_amount, status) VALUES (?, ?, 'pending')",
                             Statement.RETURN_GENERATED_KEYS)) {
                        ps.setInt(1, user.getId());
                        ps.setDouble(2, total);
                        ps.executeUpdate();
                        ResultSet keys = ps.getGeneratedKeys();
                        if (keys.next()) orderId = keys.getInt(1);
                    }
                    if (orderId > 0) {
                        try (PreparedStatement ps = conn.prepareStatement(
                                 "INSERT INTO order_items (order_id, menu_item_id, menu_item_name, quantity, price) VALUES (?,?,?,?,?)")) {
                            for (CartItem ci : cart.values()) {
                                ps.setInt(1, orderId);
                                ps.setInt(2, ci.getMenuItemId());
                                ps.setString(3, ci.getName());
                                ps.setInt(4, ci.getQuantity());
                                ps.setDouble(5, ci.getPrice());
                                ps.addBatch();
                            }
                            ps.executeBatch();
                        }
                        conn.commit();
                        cart.clear();
                        session.setAttribute("orderSuccess", "Order #" + orderId + " placed! It will be ready soon.");
                    }
                } catch (SQLException e) {
                    session.setAttribute("orderError", "Failed to place order. Please try again.");
                }
            }
        }

        resp.sendRedirect(req.getContextPath() + "/menu");
    }
}
