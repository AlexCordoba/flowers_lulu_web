<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Clientes - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>body { background-color: #fdf6f8; }</style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container-fluid py-4 px-4">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <h2 class="fw-bold mb-0">Gestion de Clientes</h2>
        <a href="${pageContext.request.contextPath}/clientes?action=nuevo"
           class="btn text-white" style="background:#1a6fbf;">
            <i class="bi bi-person-plus-fill"></i> Nuevo Cliente
        </a>
    </div>

    <c:if test="${not empty param.mensaje}">
        <div class="alert alert-success alert-dismissible fade show">
            <i class="bi bi-check-circle-fill"></i> ${param.mensaje}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <div class="card border-0 shadow-sm">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead style="background:#1a6fbf; color:white;">
                        <tr>
                            <th>#</th>
                            <th>Nombre</th>
                            <th>Email</th>
                            <th>Telefono</th>
                            <th>Direccion</th>
                            <th class="text-center">Cumpleanos</th>
                            <th class="text-center">Registrado</th>
                            <th class="text-center">Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty clientes}">
                                <tr>
                                    <td colspan="8" class="text-center text-muted py-4">
                                        No hay clientes registrados.
                                        <a href="${pageContext.request.contextPath}/clientes?action=nuevo">Registrar el primero</a>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="c" items="${clientes}">
                                    <tr>
                                        <td class="text-muted small">${c.id}</td>
                                        <td>
                                            <strong>${c.nombre}</strong>
                                            <c:if test="${c.cumpleanosProximo}">
                                                <span class="badge bg-pink ms-1" style="background:#d04080 !important;" title="Cumpleanos proximo">
                                                    &#127881;
                                                </span>
                                            </c:if>
                                        </td>
                                        <td>
                                            <c:if test="${not empty c.email}">
                                                <a href="mailto:${c.email}" class="text-decoration-none">${c.email}</a>
                                            </c:if>
                                        </td>
                                        <td>${c.telefono}</td>
                                        <td class="text-muted small" style="max-width:180px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">
                                            ${c.direccion}
                                        </td>
                                        <td class="text-center">
                                            <c:if test="${c.fechaCumpleanos != null}">
                                                <fmt:formatDate value="${c.fechaCumpleanos}" pattern="dd/MM" type="date"/>
                                            </c:if>
                                        </td>
                                        <td class="text-center small text-muted">
                                            <c:if test="${c.fechaRegistro != null}">
                                                <fmt:formatDate value="${c.fechaRegistro}" pattern="dd/MM/yyyy" type="date"/>
                                            </c:if>
                                        </td>
                                        <td class="text-center">
                                            <a href="${pageContext.request.contextPath}/clientes?action=editar&id=${c.id}"
                                               class="btn btn-sm btn-outline-primary me-1" title="Editar">
                                                <i class="bi bi-pencil-fill"></i>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/clientes?action=eliminar&id=${c.id}"
                                               class="btn btn-sm btn-outline-danger" title="Eliminar"
                                               onclick="return confirm('¿Eliminar al cliente ${c.nombre}?')">
                                                <i class="bi bi-trash-fill"></i>
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
        <div class="card-footer text-muted small">Total: ${clientes.size()} cliente(s)</div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
