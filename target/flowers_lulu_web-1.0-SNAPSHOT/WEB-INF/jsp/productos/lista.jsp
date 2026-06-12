<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Productos - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>body { background-color: #fdf6f8; }</style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container-fluid py-4 px-4">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <h2 class="fw-bold mb-0">Gestion de Productos</h2>
        <a href="${pageContext.request.contextPath}/productos?action=nuevo"
           class="btn text-white" style="background:#a83260;">
            <i class="bi bi-plus-circle"></i> Nuevo Producto
        </a>
    </div>

    <!-- Mensaje de operacion exitosa -->
    <c:if test="${not empty param.mensaje}">
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="bi bi-check-circle-fill"></i> ${param.mensaje}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <!-- Alertas de bajo stock -->
    <c:if test="${not empty bajoStock}">
        <div class="alert alert-warning">
            <i class="bi bi-exclamation-triangle-fill"></i>
            <strong>${bajoStock.size()} producto(s)</strong> con bajo stock:
            <c:forEach var="p" items="${bajoStock}" varStatus="s">
                <strong>${p.nombre}</strong> (${p.stock} uds)<c:if test="${!s.last}">, </c:if>
            </c:forEach>
        </div>
    </c:if>

    <!-- Tabla de productos -->
    <div class="card border-0 shadow-sm">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead style="background:#a83260; color:white;">
                        <tr>
                            <th>#</th>
                            <th>Nombre</th>
                            <th>Tipo</th>
                            <th class="text-end">Precio Costo</th>
                            <th class="text-end">Precio Venta</th>
                            <th class="text-end">Margen %</th>
                            <th class="text-center">Stock</th>
                            <th class="text-center">Min.</th>
                            <th class="text-center">Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty productos}">
                                <tr>
                                    <td colspan="9" class="text-center text-muted py-4">
                                        No hay productos registrados.
                                        <a href="${pageContext.request.contextPath}/productos?action=nuevo">Agregar el primero</a>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="p" items="${productos}">
                                    <tr class="${p.bajoStock ? 'table-warning' : ''}">
                                        <td class="text-muted small">${p.id}</td>
                                        <td>
                                            <strong>${p.nombre}</strong>
                                            <c:if test="${p.bajoStock}">
                                                <span class="badge bg-warning text-dark ms-1">Bajo stock</span>
                                            </c:if>
                                            <c:if test="${p.stock == 0}">
                                                <span class="badge bg-danger ms-1">Sin stock</span>
                                            </c:if>
                                            <c:if test="${not empty p.descripcion}">
                                                <br><small class="text-muted">${p.descripcion}</small>
                                            </c:if>
                                        </td>
                                        <td><span class="badge bg-secondary">${p.tipo}</span></td>
                                        <td class="text-end">$<fmt:formatNumber value="${p.precioCosto}" pattern="#,##0.00"/></td>
                                        <td class="text-end fw-bold">$<fmt:formatNumber value="${p.precioVenta}" pattern="#,##0.00"/></td>
                                        <td class="text-end text-success">
                                            <fmt:formatNumber value="${p.margenUtilidad}" pattern="#,##0.00"/>%
                                        </td>
                                        <td class="text-center">
                                            <span class="badge rounded-pill ${p.stock == 0 ? 'bg-danger' : p.bajoStock ? 'bg-warning text-dark' : 'bg-success'} fs-6">
                                                ${p.stock}
                                            </span>
                                        </td>
                                        <td class="text-center text-muted">${p.stockMinimo}</td>
                                        <td class="text-center">
                                            <a href="${pageContext.request.contextPath}/productos?action=editar&id=${p.id}"
                                               class="btn btn-sm btn-outline-primary me-1" title="Editar">
                                                <i class="bi bi-pencil-fill"></i>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/productos?action=eliminar&id=${p.id}"
                                               class="btn btn-sm btn-outline-danger"
                                               title="Eliminar"
                                               onclick="return confirm('¿Eliminar el producto ${p.nombre}?')">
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
        <div class="card-footer text-muted small">
            Total: ${productos.size()} producto(s) activo(s)
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
