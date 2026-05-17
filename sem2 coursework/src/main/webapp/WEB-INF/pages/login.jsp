<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login &ndash; KhajaHub</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login.css">
</head>
<body>
<main class="main auth-main">
    <section class="card">
        <h1>🍛 Welcome Back</h1>
        <p class="subtitle">Sign in to KhajaHub and order your favourite Nepali food.</p>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-error">${errorMessage}</div>
        </c:if>
        <c:if test="${not empty successMessage}">
            <div class="alert alert-success">${successMessage}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" placeholder="name@example.com" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="********" required>
            </div>
            <button class="btn btn-primary" type="submit">Sign In</button>
        </form>
        <p class="center">No account? <a href="${pageContext.request.contextPath}/register">Create one</a></p>
        <p class="center hint">Admin: admin@khajahub.com / admin123</p>
    </section>
</main>
<%@ include file="footer.jspf" %>
</body>
</html>
