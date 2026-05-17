<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.khajahub.config.DBConfig, com.khajahub.model.UserModel" %>
<%@ page import="java.sql.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KhajaHub &ndash; My Orders</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
</head>
<body>
<%@ include file="header.jspf" %>
<% if (_currentUser == null) { response.sendRedirect(request.getContextPath() + "/login"); return; } %>

<div class="orders-page container">
    <h2 class="section-title" style="margin-bottom:1.5rem">My Orders</h2>

    <div class="orders-table-wrap">
    <%
        try (Connection _conn = DBConfig.getConnection();
             PreparedStatement _ps = _conn.prepareStatement(
                 "SELECT id, total_amount, status, created_at FROM orders WHERE user_id = ? ORDER BY created_at DESC")) {
            _ps.setInt(1, _currentUser.getId());
            ResultSet _rs = _ps.executeQuery();
            if (!_rs.next()) {
    %>
        <div class="empty-orders">
            <span style="font-size:3rem">&#128220;</span>
            <p>No orders yet! <a href="${pageContext.request.contextPath}/menu">Browse the menu</a> and place your first order.</p>
        </div>
    <%  } else { %>
        <table class="orders-table">
            <thead>
                <tr><th>Order #</th><th>Date &amp; Time</th><th>Items</th><th>Total</th><th>Status</th></tr>
            </thead>
            <tbody>
            <%  do {
                    int    _oId   = _rs.getInt("id");
                    String _oStat = _rs.getString("status");
                    double _oTot  = _rs.getDouble("total_amount");
                    String _oDate = _rs.getString("created_at").substring(0, 16).replace("T", " ");
            %>
                <tr>
                    <td><strong>#<%= _oId %></strong></td>
                    <td><%= _oDate %></td>
                    <td class="items-cell">
                    <%
                        try (Connection _c2 = DBConfig.getConnection();
                             PreparedStatement _p2 = _c2.prepareStatement(
                                 "SELECT menu_item_name, quantity FROM order_items WHERE order_id = ?")) {
                            _p2.setInt(1, _oId);
                            ResultSet _r2 = _p2.executeQuery();
                            StringBuilder _items = new StringBuilder();
                            while (_r2.next()) {
                                if (_items.length() > 0) _items.append(", ");
                                _items.append(_r2.getString("menu_item_name"))
                                      .append(" \u00d7").append(_r2.getInt("quantity"));
                            }
                            out.print(_items.length() > 0 ? _items.toString() : "\u2014");
                        }
                    %>
                    </td>
                    <td><strong>&#2352;&#2370; <%= String.format("%.0f", _oTot) %></strong></td>
                    <td><span class="status-badge status-<%= _oStat %>"><%= _oStat %></span></td>
                </tr>
            <%  } while (_rs.next()); %>
            </tbody>
        </table>
    <%  }
        } catch (SQLException e) { %><p class="error-msg">Could not load orders.</p><% } %>
    </div>

    <div style="margin-top:1.5rem">
        <a class="btn-see-all" href="${pageContext.request.contextPath}/menu">&#8592; Back to Menu</a>
    </div>
</div>

<%@ include file="footer.jspf" %>
</body>
</html>
