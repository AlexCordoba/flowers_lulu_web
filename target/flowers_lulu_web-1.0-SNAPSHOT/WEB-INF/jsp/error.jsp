<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Error - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>body { background-color: #fdf6f8; }</style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container py-5 text-center" style="max-width:600px;">
    <i class="bi bi-exclamation-octagon-fill text-danger" style="font-size:5rem;"></i>
    <h2 class="mt-3 fw-bold">Ocurrio un Error</h2>

    <c:choose>
        <c:when test="${not empty errorMensaje}">
            <div class="alert alert-danger mt-3 text-start">
                <strong>Detalle:</strong> ${errorMensaje}
            </div>
        </c:when>
        <c:when test="${pageContext.errorData.statusCode == 404}">
            <p class="text-muted mt-2">La pagina que buscas no existe.</p>
        </c:when>
        <c:otherwise>
            <p class="text-muted mt-2">Error interno del servidor.</p>
        </c:otherwise>
    </c:choose>

    <a href="${pageContext.request.contextPath}/index.jsp" class="btn text-white mt-3" style="background:#a83260;">
        <i class="bi bi-house-fill"></i> Ir al Inicio
    </a>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
