<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
</head>
<body>
<%@ include file="header.jspf" %>
<main class="main">
    <section class="card center">
        <h1>Dashboard</h1>
        <p class="subtitle">Welcome, ${displayName}.</p>
        <p>You are logged in successfully.</p>
        <p><a href="${pageContext.request.contextPath}/logout">Logout</a></p>
    </section>
</main>
<%@ include file="footer.jspf" %>
</body>
</html>
