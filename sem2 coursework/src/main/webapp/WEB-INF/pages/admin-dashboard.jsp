<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.khajahub.config.DBConfig, com.khajahub.model.UserModel" %>
<%@ page import="java.sql.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KhajaHub &ndash; Admin Panel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
</head>
<body>
<%@ include file="header.jspf" %>
<% if (_currentUser == null || !"admin".equals(_currentUser.getRole())) { response.sendRedirect(request.getContextPath() + "/login"); return; } %>

<div class="admin-container">
    <h2 class="admin-title">Admin Dashboard</h2>

    <!-- ── Stats Row ── -->
    <div class="stats-row">
    <%
        int    _totalOrders  = 0;
        double _totalRevenue = 0;
        int    _totalItems   = 0;
        int    _totalUsers   = 0;
        try (Connection _conn = DBConfig.getConnection()) {
            try (Statement _st = _conn.createStatement();
                 ResultSet _rs = _st.executeQuery(
                     "SELECT COUNT(*) AS cnt, COALESCE(SUM(total_amount),0) AS rev FROM orders")) {
                if (_rs.next()) { _totalOrders = _rs.getInt("cnt"); _totalRevenue = _rs.getDouble("rev"); }
            }
            try (Statement _st = _conn.createStatement();
                 ResultSet _rs = _st.executeQuery("SELECT COUNT(*) FROM menu_items")) {
                if (_rs.next()) _totalItems = _rs.getInt(1);
            }
            try (Statement _st = _conn.createStatement();
                 ResultSet _rs = _st.executeQuery("SELECT COUNT(*) FROM users WHERE role = 'user'")) {
                if (_rs.next()) _totalUsers = _rs.getInt(1);
            }
        } catch (SQLException e) { /* stats unavailable */ }
    %>
        <div class="stat-card">
            <div class="stat-icon">📦</div>
            <div class="stat-val"><%= _totalOrders %></div>
            <div class="stat-label">Total Orders</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon">💰</div>
            <div class="stat-val">रू <%= String.format("%.0f", _totalRevenue) %></div>
            <div class="stat-label">Total Revenue</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon">🍽️</div>
            <div class="stat-val"><%= _totalItems %></div>
            <div class="stat-label">Menu Items</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon">👤</div>
            <div class="stat-val"><%= _totalUsers %></div>
            <div class="stat-label">Registered Users</div>
        </div>
    </div>

    <!-- ── All Orders ── -->
    <section class="admin-section">
        <h3 class="admin-section-title">All Orders</h3>
        <div class="table-wrap">
        <%
            try (Connection _conn = DBConfig.getConnection();
                 PreparedStatement _ps = _conn.prepareStatement(
                     "SELECT o.id, u.full_name, o.total_amount, o.status, o.created_at " +
                     "FROM orders o JOIN users u ON o.user_id = u.id ORDER BY o.created_at DESC");
                 ResultSet _rs = _ps.executeQuery()) {
                if (!_rs.next()) {
        %>
            <p class="empty-msg">No orders yet.</p>
        <%      } else { %>
            <table class="admin-table">
                <thead>
                    <tr>
                        <th>Order #</th><th>Customer</th><th>Total</th>
                        <th>Date &amp; Time</th><th>Status</th><th>Update</th>
                    </tr>
                </thead>
                <tbody>
                <%  do {
                        int    _oId   = _rs.getInt("id");
                        String _cust  = _rs.getString("full_name");
                        double _oTot  = _rs.getDouble("total_amount");
                        String _oStat = _rs.getString("status");
                        String _oDate = _rs.getString("created_at").substring(0, 16).replace("T", " ");
                %>
                    <tr>
                        <td>#<%= _oId %></td>
                        <td><%= _cust %></td>
                        <td>रू <%= String.format("%.0f", _oTot) %></td>
                        <td><%= _oDate %></td>
                        <td><span class="status-badge status-<%= _oStat %>"><%= _oStat %></span></td>
                        <td>
                            <form method="post" action="${pageContext.request.contextPath}/admin" class="inline-form">
                                <input type="hidden" name="action" value="updateStatus">
                                <input type="hidden" name="orderId" value="<%= _oId %>">
                                <select name="status" class="status-select">
                                    <option value="pending"   <%= "pending".equals(_oStat)   ? "selected" : "" %>>Pending</option>
                                    <option value="preparing" <%= "preparing".equals(_oStat) ? "selected" : "" %>>Preparing</option>
                                    <option value="ready"     <%= "ready".equals(_oStat)     ? "selected" : "" %>>Ready</option>
                                    <option value="delivered" <%= "delivered".equals(_oStat) ? "selected" : "" %>>Delivered</option>
                                    <option value="cancelled" <%= "cancelled".equals(_oStat) ? "selected" : "" %>>Cancelled</option>
                                </select>
                                <button type="submit" class="btn-update">Update</button>
                            </form>
                        </td>
                    </tr>
                <%  } while (_rs.next()); %>
                </tbody>
            </table>
        <%  }
            } catch (SQLException e) { %>
            <p class="error-msg">Could not load orders.</p>
        <%  } %>
        </div>
    </section>

    <!-- ── Menu Items Management ── -->
    <section class="admin-section">
        <h3 class="admin-section-title">Menu Management</h3>
        <div class="table-wrap">
        <%
            try (Connection _conn = DBConfig.getConnection();
                 Statement _st = _conn.createStatement();
                 ResultSet _rs = _st.executeQuery(
                     "SELECT id, name, category, price, available, image_url, description FROM menu_items ORDER BY category, name")) {
        %>
            <table class="admin-table">
                <thead>
                    <tr><th>Name</th><th>Category</th><th>Price</th><th>Status</th><th>Actions</th></tr>
                </thead>
                <tbody>
                <% while (_rs.next()) {
                       int     _mId  = _rs.getInt("id");
                       String  _mNm  = _rs.getString("name");
                       String  _mCat = _rs.getString("category");
                       double  _mPr  = _rs.getDouble("price");
                       boolean _mAvl = _rs.getBoolean("available");
                       String  _mImg = _rs.getString("image_url");
                       String  _mDesc= _rs.getString("description");
                %>
                    <tr class="<%= _mAvl ? "" : "row-disabled" %>">
                        <td><%= _mNm %></td>
                        <td><%= _mCat %></td>
                        <td>&#2352;&#2370; <%= String.format("%.0f", _mPr) %></td>
                        <td>
                            <span class="avail-badge <%= _mAvl ? "avail-yes" : "avail-no" %>">
                                <%= _mAvl ? "Available" : "Unavailable" %>
                            </span>
                        </td>
                        <td class="action-cell">
                            <form method="post" action="${pageContext.request.contextPath}/admin" class="inline-form">
                                <input type="hidden" name="action" value="toggleItem">
                                <input type="hidden" name="itemId" value="<%= _mId %>">
                                <button type="submit" class="btn-toggle <%= _mAvl ? "btn-disable" : "btn-enable" %>">
                                    <%= _mAvl ? "Disable" : "Enable" %>
                                </button>
                            </form>
                            <button type="button" class="btn-edit" onclick="toggleEdit(<%= _mId %>)">Edit</button>
                        </td>
                    </tr>
                    <tr class="edit-row" id="edit-row-<%= _mId %>" style="display:none">
                        <td colspan="5">
                            <form method="post" action="${pageContext.request.contextPath}/admin" class="edit-item-form">
                                <input type="hidden" name="action" value="updateItem">
                                <input type="hidden" name="itemId" value="<%= _mId %>">
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Name</label>
                                        <input type="text" name="name" value="<%= _mNm %>" required>
                                    </div>
                                    <div class="form-group">
                                        <label>Price (&#2352;&#2370;)</label>
                                        <input type="number" name="price" value="<%= String.format("%.0f", _mPr) %>" required min="1">
                                    </div>
                                    <div class="form-group">
                                        <label>Category</label>
                                        <select name="category">
                                            <option <%= "Main Course".equals(_mCat) ? "selected" : "" %>>Main Course</option>
                                            <option <%= "Snacks".equals(_mCat) ? "selected" : "" %>>Snacks</option>
                                            <option <%= "Beverages".equals(_mCat) ? "selected" : "" %>>Beverages</option>
                                            <option <%= "Desserts".equals(_mCat) ? "selected" : "" %>>Desserts</option>
                                            <option <%= "Other".equals(_mCat) ? "selected" : "" %>>Other</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Image (URL or images/filename.jpg)</label>
                                        <input type="text" name="imageUrl" value="<%= _mImg %>">
                                    </div>
                                    <div class="form-group">
                                        <label>Description</label>
                                        <input type="text" name="description" value="<%= _mDesc %>">
                                    </div>
                                </div>
                                <button type="submit" class="btn-add-item">Save Changes</button>
                                <button type="button" class="btn-toggle btn-disable" onclick="toggleEdit(<%= _mId %>)">Cancel</button>
                            </form>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <%  } catch (SQLException e) { %>
            <p class="error-msg">Could not load menu items.</p>
        <%  } %>
        </div>
    </section>

    <!-- ── Add New Menu Item ── -->
    <section class="admin-section">
        <h3 class="admin-section-title">Add New Menu Item</h3>
        <form method="post" action="${pageContext.request.contextPath}/admin" class="add-item-form">
            <input type="hidden" name="action" value="addItem">
            <div class="form-row">
                <div class="form-group">
                    <label>Name *</label>
                    <input type="text" name="name" required placeholder="e.g. Puri Tarkari">
                </div>
                <div class="form-group">
                    <label>Price (रू) *</label>
                    <input type="number" name="price" required min="1" step="0.01" placeholder="85">
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Category</label>
                    <select name="category">
                        <option>Main Course</option>
                        <option>Snacks</option>
                        <option>Beverages</option>
                        <option>Desserts</option>
                        <option>Other</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Image URL</label>
                    <input type="url" name="imageUrl" placeholder="https://images.unsplash.com/...">
                </div>
            </div>
            <div class="form-group">
                <label>Description</label>
                <textarea name="description" rows="2" placeholder="Short description of the dish..."></textarea>
            </div>
            <button type="submit" class="btn-add-item">+ Add to Menu</button>
        </form>
    </section>

</div>

<%@ include file="footer.jspf" %>
<script>
function toggleEdit(id) {
    var row = document.getElementById('edit-row-' + id);
    row.style.display = row.style.display === 'none' ? 'table-row' : 'none';
}
</script>
<style>
.btn-edit { background:#e8a838; color:#fff; border:none; padding:0.35rem 0.8rem; border-radius:6px; cursor:pointer; font-size:0.82rem; font-weight:700; margin-left:4px; }
.btn-edit:hover { background:#c8881a; }
.edit-row td { background:#f9fbff; padding:1rem; }
.edit-item-form { display:flex; flex-direction:column; gap:0.5rem; }
.action-cell { display:flex; gap:4px; align-items:center; flex-wrap:wrap; }
</style>
</body>
</html>
