<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Ventas - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>body { background-color: #fdf6f8; }</style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container-fluid py-4 px-4">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <h2 class="fw-bold mb-0">Historial de Ventas</h2>
        <a href="${pageContext.request.contextPath}/ventas?action=nueva"
           class="btn text-white" style="background:#1e8a4a;">
            <i class="bi bi-cart-plus-fill"></i> Nueva Venta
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
                    <thead style="background:#1e8a4a; color:white;">
                        <tr>
                            <th>#</th>
                            <th>Fecha</th>
                            <th>Cliente</th>
                            <th class="text-end">Subtotal</th>
                            <th class="text-end">Descuento</th>
                            <th class="text-end">Total</th>
                            <th class="text-center">Metodo Pago</th>
                            <th class="text-center">Estado</th>
                            <th class="text-center">Detalle</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty ventas}">
                                <tr>
                                    <td colspan="9" class="text-center text-muted py-4">
                                        No hay ventas registradas.
                                        <a href="${pageContext.request.contextPath}/ventas?action=nueva">Registrar la primera</a>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="v" items="${ventas}">
                                    <tr>
                                        <td class="text-muted small">#${v.id}</td>
                                        <td class="small">
                                            <fmt:formatDate value="${v.fecha}" pattern="dd/MM/yyyy HH:mm" type="both"/>
                                        </td>
                                        <td>${v.nombreCliente}</td>
                                        <td class="text-end">$<fmt:formatNumber value="${v.subtotal}" pattern="#,##0.00"/></td>
                                        <td class="text-end text-danger">
                                            <c:if test="${v.descuento > 0}">-$<fmt:formatNumber value="${v.descuento}" pattern="#,##0.00"/></c:if>
                                        </td>
                                        <td class="text-end fw-bold text-success">$<fmt:formatNumber value="${v.total}" pattern="#,##0.00"/></td>
                                        <td class="text-center">
                                            <span class="badge bg-secondary">${v.metodoPago}</span>
                                        </td>
                                        <td class="text-center">
                                            <span class="badge ${v.estado == 'completada' ? 'bg-success' : 'bg-warning text-dark'}">
                                                ${v.estado}
                                            </span>
                                        </td>
                                        <td class="text-center">
                                            <a href="${pageContext.request.contextPath}/ventas?action=ver&id=${v.id}"
                                               class="btn btn-sm btn-outline-success" title="Ver detalle">
                                                <i class="bi bi-eye-fill"></i>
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
        <div class="card-footer text-muted small">Total: ${ventas.size()} venta(s)</div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
