<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Home</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<%@ include file="header.jspf" %>
<main class="main">
    <section class="card center">
        <h1>Welcome to Student Portal</h1>
        <p class="subtitle">Servlet + JSP MVC application with secure page routing.</p>
        <p><a href="${pageContext.request.contextPath}/login">Go to Login</a></p>
    </section>
</main>
<%@ include file="footer.jspf" %>
</body>
</html>
