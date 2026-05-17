<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.khajahub.config.DBConfig, com.khajahub.model.UserModel" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KhajaHub - Home</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css">
</head>
<body>
<%@ include file="header.jspf" %>
<% if (_currentUser == null) { response.sendRedirect(request.getContextPath() + "/login"); return; } %>

<div class="home-page">

    <section class="welcome-banner">
        <div class="container">
            <h1>Namaste, <%= _currentUser.getFullName().split(" ")[0] %>! &#127859;</h1>
            <p>What would you like today? Browse our fresh Nepali menu and order in seconds.</p>
            <div class="welcome-actions">
                <a class="btn-hero" href="${pageContext.request.contextPath}/menu">Browse Menu</a>
                <a class="btn-hero btn-outline" href="${pageContext.request.contextPath}/orders">My Orders</a>
            </div>
        </div>
    </section>

    <section class="container categories-section">
        <h2 class="section-heading">What are you craving?</h2>
        <div class="category-cards">
            <a href="${pageContext.request.contextPath}/menu" class="cat-card">
                <span class="cat-icon">&#127858;</span><span>Main Course</span>
            </a>
            <a href="${pageContext.request.contextPath}/menu" class="cat-card">
                <span class="cat-icon">&#129369;</span><span>Snacks</span>
            </a>
            <a href="${pageContext.request.contextPath}/menu" class="cat-card">
                <span class="cat-icon">&#9749;</span><span>Beverages</span>
            </a>
            <a href="${pageContext.request.contextPath}/menu" class="cat-card">
                <span class="cat-icon">&#127849;</span><span>Desserts</span>
            </a>
        </div>
    </section>

    <section class="container featured-section">
        <h2 class="section-heading">Popular Today</h2>
        <div class="featured-grid">
        <%
            try (Connection _conn = DBConfig.getConnection();
                 PreparedStatement _ps = _conn.prepareStatement(
                     "SELECT id, name, price, image_url FROM menu_items WHERE available = 1 LIMIT 4");
                 ResultSet _rs = _ps.executeQuery()) {
                while (_rs.next()) {
                    String _name  = _rs.getString("name");
                    double _price = _rs.getDouble("price");
                    String _img   = _rs.getString("image_url");
                    String _imgSrc = _img.startsWith("http") ? _img : request.getContextPath() + "/" + _img;
        %>
            <div class="featured-card">
                <img src="<%= _imgSrc %>" alt="<%= _name %>"
                     onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=220&fit=crop'">
                <div class="featured-info">
                    <span class="featured-name"><%= _name %></span>
                    <span class="featured-price">&#2352;&#2370; <%= String.format("%.0f", _price) %></span>
                </div>
            </div>
        <%      }
            } catch (SQLException e) { %><p>Could not load featured items.</p><% } %>
        </div>
        <div class="see-all-wrap">
            <a class="btn-see-all" href="${pageContext.request.contextPath}/menu">See Full Menu &rarr;</a>
        </div>
    </section>

</div>

<%@ include file="footer.jspf" %>
</body>
</html>
