<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Reportes - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>body { background-color: #fdf6f8; }</style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container-fluid py-4 px-4">

    <h2 class="fw-bold mb-4">Reportes y Estadisticas</h2>

    <!-- Filtro por fecha -->
    <div class="card border-0 shadow-sm mb-4">
        <div class="card-body">
            <form action="${pageContext.request.contextPath}/reportes" method="get" class="row g-3 align-items-end">
                <div class="col-md-3">
                    <label for="desde" class="form-label fw-semibold">Desde</label>
                    <input type="date" id="desde" name="desde" class="form-control" value="${desde}">
                </div>
                <div class="col-md-3">
                    <label for="hasta" class="form-label fw-semibold">Hasta</label>
                    <input type="date" id="hasta" name="hasta" class="form-control" value="${hasta}">
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn text-white w-100" style="background:#a83260;">
                        <i class="bi bi-search"></i> Filtrar
                    </button>
                </div>
                <div class="col-md-2">
                    <a href="${pageContext.request.contextPath}/reportes" class="btn btn-outline-secondary w-100">
                        Limpiar
                    </a>
                </div>
            </form>
        </div>
    </div>

    <!-- Tarjetas resumen -->
    <div class="row g-4 mb-4">
        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm p-3 text-center">
                <i class="bi bi-cart-check-fill fs-1 text-success"></i>
                <h3 class="fw-bold mt-2">${cantVentasHoy}</h3>
                <p class="text-muted mb-0">Ventas Hoy</p>
            </div>
        </div>
        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm p-3 text-center">
                <i class="bi bi-cash-stack fs-1 text-primary"></i>
                <h3 class="fw-bold mt-2 text-success">$<fmt:formatNumber value="${totalVentasHoy}" pattern="#,##0"/></h3>
                <p class="text-muted mb-0">Ingresos Hoy</p>
            </div>
        </div>
        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm p-3 text-center">
                <i class="bi bi-box-seam-fill fs-1 text-warning"></i>
                <h3 class="fw-bold mt-2">${totalProductos}</h3>
                <p class="text-muted mb-0">Productos Activos</p>
            </div>
        </div>
        <div class="col-sm-6 col-xl-3">
            <div class="card border-0 shadow-sm p-3 text-center">
                <i class="bi bi-people-fill fs-1" style="color:#a83260;"></i>
                <h3 class="fw-bold mt-2">${totalClientes}</h3>
                <p class="text-muted mb-0">Clientes Registrados</p>
            </div>
        </div>
    </div>

    <div class="row g-4">

        <!-- Ventas en rango -->
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm">
                <div class="card-header fw-bold" style="background:#1e8a4a; color:white;">
                    <i class="bi bi-receipt"></i> Ventas del ${desde} al ${hasta}
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive" style="max-height:350px; overflow-y:auto;">
                        <table class="table table-sm table-hover align-middle mb-0">
                            <thead class="table-light sticky-top">
                                <tr>
                                    <th>#</th>
                                    <th>Fecha</th>
                                    <th>Cliente</th>
                                    <th class="text-end">Total</th>
                                    <th class="text-center">Pago</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty ventasPorFecha}">
                                        <tr><td colspan="5" class="text-center text-muted py-3">Sin ventas en el periodo.</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:set var="sumTotal" value="0"/>
                                        <c:forEach var="v" items="${ventasPorFecha}">
                                            <c:set var="sumTotal" value="${sumTotal + v.total}"/>
                                            <tr>
                                                <td class="text-muted small">#${v.id}</td>
                                                <td class="small">
                                                    <fmt:formatDate value="${v.fecha}" pattern="dd/MM/yy HH:mm" type="both"/>
                                                </td>
                                                <td>${v.nombreCliente}</td>
                                                <td class="text-end fw-bold text-success">
                                                    $<fmt:formatNumber value="${v.total}" pattern="#,##0.00"/>
                                                </td>
                                                <td class="text-center">
                                                    <span class="badge bg-secondary">${v.metodoPago}</span>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                        <tr class="table-success">
                                            <td colspan="3" class="text-end fw-bold">Total periodo:</td>
                                            <td class="text-end fw-bold text-success">
                                                $<fmt:formatNumber value="${sumTotal}" pattern="#,##0.00"/>
                                            </td>
                                            <td></td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- Top productos mas vendidos -->
        <div class="col-lg-5">
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header fw-bold" style="background:#a83260; color:white;">
                    <i class="bi bi-trophy-fill"></i> Top Productos Mas Vendidos
                </div>
                <div class="card-body p-0">
                    <table class="table table-sm table-hover mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Producto</th>
                                <th class="text-center">Uds Vendidas</th>
                                <th class="text-end">Ingresos</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty topProductos}">
                                    <tr><td colspan="4" class="text-center text-muted py-3">Sin datos.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="tp" items="${topProductos}" varStatus="s">
                                        <tr>
                                            <td class="text-muted">${s.index + 1}</td>
                                            <td><strong>${tp.nombre}</strong></td>
                                            <td class="text-center">
                                                <span class="badge bg-primary">${tp.totalVendido}</span>
                                            </td>
                                            <td class="text-end text-success">
                                                $<fmt:formatNumber value="${tp.totalIngresos}" pattern="#,##0.00"/>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Alerta de bajo stock -->
            <div class="card border-0 shadow-sm">
                <div class="card-header fw-bold bg-warning">
                    <i class="bi bi-exclamation-triangle-fill"></i> Productos con Bajo Stock
                </div>
                <div class="card-body p-0">
                    <table class="table table-sm mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Producto</th>
                                <th class="text-center">Stock</th>
                                <th class="text-center">Minimo</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty bajoStock}">
                                    <tr><td colspan="3" class="text-center text-success py-3">
                                        <i class="bi bi-check-circle-fill"></i> Stock OK en todos los productos.
                                    </td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="p" items="${bajoStock}">
                                        <tr class="${p.stock == 0 ? 'table-danger' : 'table-warning'}">
                                            <td>${p.nombre}</td>
                                            <td class="text-center">
                                                <span class="badge ${p.stock == 0 ? 'bg-danger' : 'bg-warning text-dark'}">${p.stock}</span>
                                            </td>
                                            <td class="text-center text-muted">${p.stockMinimo}</td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
