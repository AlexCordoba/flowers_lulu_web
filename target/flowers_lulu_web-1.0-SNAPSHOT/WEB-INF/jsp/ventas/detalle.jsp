<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Detalle Venta #${venta.id} - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body { background-color: #fdf6f8; }
        @media print {
            .no-print { display: none !important; }
            body { background: white; }
        }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container py-4" style="max-width:800px;">

    <div class="d-flex justify-content-between align-items-center mb-4 no-print">
        <div class="d-flex align-items-center">
            <a href="${pageContext.request.contextPath}/ventas" class="btn btn-link text-decoration-none text-dark me-2">
                <i class="bi bi-arrow-left fs-5"></i>
            </a>
            <h2 class="fw-bold mb-0">Detalle de Venta #${venta.id}</h2>
        </div>
        <button onclick="window.print()" class="btn btn-outline-secondary">
            <i class="bi bi-printer-fill"></i> Imprimir
        </button>
    </div>

    <c:if test="${not empty param.mensaje}">
        <div class="alert alert-success alert-dismissible fade show no-print">
            <i class="bi bi-check-circle-fill"></i> ${param.mensaje}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${venta == null}">
            <div class="alert alert-danger">No se encontro la venta.</div>
        </c:when>
        <c:otherwise>

            <!-- Encabezado recibo -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header text-center py-3" style="background:linear-gradient(135deg,#1e8a4a,#27ae60); color:white;">
                    <h4 class="mb-0 fw-bold">FLORISTERIA LULU</h4>
                    <small>Recibo de Venta #${venta.id}</small>
                </div>
                <div class="card-body">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <table class="table table-borderless table-sm mb-0">
                                <tr><th class="text-muted fw-normal">Fecha:</th>
                                    <td><fmt:formatDate value="${venta.fecha}" pattern="dd/MM/yyyy HH:mm" type="both"/></td></tr>
                                <tr><th class="text-muted fw-normal">Cliente:</th>
                                    <td><strong>${venta.nombreCliente}</strong></td></tr>
                                <tr><th class="text-muted fw-normal">Metodo Pago:</th>
                                    <td><span class="badge bg-secondary">${venta.metodoPago}</span></td></tr>
                            </table>
                        </div>
                        <div class="col-md-6">
                            <table class="table table-borderless table-sm mb-0">
                                <tr><th class="text-muted fw-normal">Estado:</th>
                                    <td>
                                        <span class="badge ${venta.estado == 'completada' ? 'bg-success' : 'bg-warning text-dark'}">
                                            ${venta.estado}
                                        </span>
                                    </td>
                                </tr>
                                <c:if test="${not empty venta.notas}">
                                    <tr><th class="text-muted fw-normal">Notas:</th>
                                        <td>${venta.notas}</td></tr>
                                </c:if>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Detalle de productos -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header fw-bold">Productos</div>
                <div class="card-body p-0">
                    <table class="table align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Producto</th>
                                <th class="text-center">Cantidad</th>
                                <th class="text-end">Precio Unit.</th>
                                <th class="text-end">Subtotal</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="d" items="${venta.detalles}">
                                <tr>
                                    <td>${d.nombreProducto}</td>
                                    <td class="text-center">${d.cantidad}</td>
                                    <td class="text-end">$<fmt:formatNumber value="${d.precioUnitario}" pattern="#,##0.00"/></td>
                                    <td class="text-end fw-bold">$<fmt:formatNumber value="${d.subtotal}" pattern="#,##0.00"/></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                        <tfoot class="table-light">
                            <tr>
                                <td colspan="3" class="text-end text-muted">Subtotal:</td>
                                <td class="text-end">$<fmt:formatNumber value="${venta.subtotal}" pattern="#,##0.00"/></td>
                            </tr>
                            <c:if test="${venta.descuento > 0}">
                                <tr>
                                    <td colspan="3" class="text-end text-danger">Descuento:</td>
                                    <td class="text-end text-danger">-$<fmt:formatNumber value="${venta.descuento}" pattern="#,##0.00"/></td>
                                </tr>
                            </c:if>
                            <tr>
                                <td colspan="3" class="text-end fw-bold fs-5">TOTAL:</td>
                                <td class="text-end fw-bold fs-5 text-success">
                                    $<fmt:formatNumber value="${venta.total}" pattern="#,##0.00"/>
                                </td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>

            <div class="text-center text-muted small no-print">
                <p>Gracias por su compra en Floristeria Lulu.</p>
            </div>

        </c:otherwise>
    </c:choose>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
