<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Server Error</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/error.css">
</head>
<body>
<%@ include file="header.jspf" %>
<main class="main">
    <section class="card center">
        <h1>500</h1>
        <p class="subtitle">Something went wrong.</p>
        <p>Please try again later.</p>
        <p><a href="${pageContext.request.contextPath}/home">Back to Home</a></p>
    </section>
</main>
<%@ include file="footer.jspf" %>
</body>
</html>
