<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.khajahub.config.DBConfig, com.khajahub.model.CartItem, com.khajahub.model.UserModel" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    UserModel _currentUser = (UserModel) session.getAttribute("loggedInUser");
    if (_currentUser == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }

    @SuppressWarnings("unchecked")
    Map<Integer, CartItem> cart = (Map<Integer, CartItem>) session.getAttribute("cart");
    if (cart == null) { cart = new LinkedHashMap<>(); session.setAttribute("cart", cart); }

    double cartTotal = cart.values().stream().mapToDouble(CartItem::getSubtotal).sum();

    String orderSuccess = (String) session.getAttribute("orderSuccess");
    String orderError   = (String) session.getAttribute("orderError");
    session.removeAttribute("orderSuccess");
    session.removeAttribute("orderError");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KhajaHub – Order Food</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
</head>
<body>
<%@ include file="header.jspf" %>

<div class="dashboard-layout">

    <!-- ── LEFT: Menu + Orders ── -->
    <main class="dashboard-main">

        <% if (orderSuccess != null) { %>
        <div class="alert alert-success"><%= orderSuccess %></div>
        <% } %>
        <% if (orderError != null) { %>
        <div class="alert alert-error"><%= orderError %></div>
        <% } %>

        <h2 class="section-title">Today's Menu</h2>

        <div class="category-tabs">
            <button class="cat-tab active" onclick="filterCat('all',this)">All</button>
            <button class="cat-tab" onclick="filterCat('Main Course',this)">Main Course</button>
            <button class="cat-tab" onclick="filterCat('Snacks',this)">Snacks</button>
            <button class="cat-tab" onclick="filterCat('Beverages',this)">Beverages</button>
            <button class="cat-tab" onclick="filterCat('Desserts',this)">Desserts</button>
        </div>

        <div class="menu-grid" id="menuGrid">
        <%
            try (Connection _conn = DBConfig.getConnection();
                 PreparedStatement _ps = _conn.prepareStatement(
                     "SELECT id, name, description, price, category, image_url FROM menu_items WHERE available = 1 ORDER BY category, name");
                 ResultSet _rs = _ps.executeQuery()) {
                while (_rs.next()) {
                    int    _id    = _rs.getInt("id");
                    String _name  = _rs.getString("name");
                    String _desc  = _rs.getString("description");
                    double _price = _rs.getDouble("price");
                    String _cat   = _rs.getString("category");
                    String _img   = _rs.getString("image_url");
        %>
            <div class="menu-card" data-cat="<%= _cat %>">
                <img src="<%= _img %>" alt="<%= _name %>" class="menu-card-img"
                     onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=280&fit=crop'">
                <div class="menu-card-body">
                    <span class="menu-badge"><%= _cat %></span>
                    <h3 class="menu-card-name"><%= _name %></h3>
                    <p class="menu-card-desc"><%= _desc %></p>
                    <div class="menu-card-footer">
                        <span class="menu-price">रू <%= String.format("%.0f", _price) %></span>
                        <form method="post" action="${pageContext.request.contextPath}/cart">
                            <input type="hidden" name="action" value="add">
                            <input type="hidden" name="itemId" value="<%= _id %>">
                            <button type="submit" class="btn-add">+ Add</button>
                        </form>
                    </div>
                </div>
            </div>
        <%
                }
            } catch (SQLException e) {
        %>
            <p class="error-msg">Could not load menu items.</p>
        <%  } %>
        </div>

        <!-- My Orders -->
        <h2 class="section-title mt-4">My Orders</h2>
        <div class="orders-table-wrap">
        <%
            boolean _hasOrders = false;
            try (Connection _conn = DBConfig.getConnection();
                 PreparedStatement _ps = _conn.prepareStatement(
                     "SELECT id, total_amount, status, created_at FROM orders WHERE user_id = ? ORDER BY created_at DESC")) {
                _ps.setInt(1, _currentUser.getId());
                ResultSet _rs = _ps.executeQuery();
                if (_rs.next()) {
                    _hasOrders = true;
        %>
            <table class="orders-table">
                <thead>
                    <tr>
                        <th>Order #</th><th>Date &amp; Time</th><th>Total</th><th>Status</th><th>Items</th>
                    </tr>
                </thead>
                <tbody>
                <%  do {
                        int    _oId   = _rs.getInt("id");
                        String _oStat = _rs.getString("status");
                        double _oTot  = _rs.getDouble("total_amount");
                        String _oDate = _rs.getString("created_at").substring(0, 16).replace("T", " ");
                %>
                    <tr>
                        <td>#<%= _oId %></td>
                        <td><%= _oDate %></td>
                        <td>रू <%= String.format("%.0f", _oTot) %></td>
                        <td><span class="status-badge status-<%= _oStat %>"><%= _oStat %></span></td>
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
                                          .append(" ×").append(_r2.getInt("quantity"));
                                }
                                out.print(_items.length() > 0 ? _items.toString() : "—");
                            }
                        %>
                        </td>
                    </tr>
                <%  } while (_rs.next()); %>
                </tbody>
            </table>
        <%  } else { %>
            <p class="empty-msg">No orders yet — add something from the menu!</p>
        <%  }
            } catch (SQLException e) { %>
            <p class="error-msg">Could not load orders.</p>
        <%  } %>
        </div>
    </main>

    <!-- ── RIGHT: Cart Sidebar ── -->
    <aside class="cart-sidebar">
        <h3 class="cart-title">🛒 Cart</h3>
        <% if (cart.isEmpty()) { %>
            <div class="cart-empty">
                <span class="cart-empty-icon">🍽️</span>
                <p>Your cart is empty.<br>Pick something tasty!</p>
            </div>
        <% } else { %>
            <ul class="cart-list">
            <% for (CartItem ci : cart.values()) { %>
                <li class="cart-item">
                    <div class="ci-info">
                        <span class="ci-name"><%= ci.getName() %></span>
                        <span class="ci-qty">× <%= ci.getQuantity() %></span>
                    </div>
                    <div class="ci-right">
                        <span class="ci-price">रू <%= String.format("%.0f", ci.getSubtotal()) %></span>
                        <form method="post" action="${pageContext.request.contextPath}/cart" style="display:inline">
                            <input type="hidden" name="action" value="remove">
                            <input type="hidden" name="itemId" value="<%= ci.getMenuItemId() %>">
                            <button type="submit" class="btn-remove" title="Remove">✕</button>
                        </form>
                    </div>
                </li>
            <% } %>
            </ul>
            <div class="cart-total">
                <span>Total</span>
                <span class="cart-total-amt">रू <%= String.format("%.0f", cartTotal) %></span>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/cart">
                <input type="hidden" name="action" value="place">
                <button type="submit" class="btn-place-order">Place Order</button>
            </form>
        <% } %>
    </aside>

</div>

<%@ include file="footer.jspf" %>

<script>
function filterCat(cat, btn) {
    document.querySelectorAll('.cat-tab').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    document.querySelectorAll('.menu-card').forEach(c => {
        c.style.display = (cat === 'all' || c.dataset.cat === cat) ? '' : 'none';
    });
}
</script>
</body>
</html>
