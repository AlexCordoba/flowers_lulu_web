<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="com.mycompany.flowers_lulu_web.dao.ProductoDAO" %>
<%@ page import="com.mycompany.flowers_lulu_web.dao.ClienteDAO" %>
<%@ page import="com.mycompany.flowers_lulu_web.dao.VentaDAO" %>
<%@ page import="com.mycompany.flowers_lulu_web.model.Producto" %>
<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
<%
    ProductoDAO pDao  = new ProductoDAO();
    ClienteDAO  cDao  = new ClienteDAO();
    VentaDAO    vDao  = new VentaDAO();

    int totalProductos  = 0;
    int totalClientes   = 0;
    int ventasHoy       = 0;
    int alertasStock    = 0;
    BigDecimal montoHoy = BigDecimal.ZERO;
    List<Producto> bajoStock = null;

    String dbError = null;
    try {
        totalProductos = pDao.contarTotal();
        totalClientes  = cDao.contarTotal();
        ventasHoy      = vDao.cantidadVentasHoy();
        montoHoy       = vDao.totalVentasHoy();
        bajoStock      = pDao.obtenerBajoStock();
        alertasStock   = bajoStock.size();
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    request.setAttribute("totalProductos", totalProductos);
    request.setAttribute("totalClientes",  totalClientes);
    request.setAttribute("ventasHoy",      ventasHoy);
    request.setAttribute("montoHoy",       montoHoy);
    request.setAttribute("alertasStock",   alertasStock);
    request.setAttribute("bajoStock",      bajoStock);
    request.setAttribute("dbError",        dbError);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Floristeria Lulu - Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body { background-color: #fdf6f8; }
        .card-stat { border: none; border-radius: 12px; box-shadow: 0 2px 12px rgba(0,0,0,.1); }
        .card-stat .display-6 { font-weight: 700; }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container-fluid py-4 px-4">

    <h2 class="mb-4 fw-bold text-dark">Panel de Control</h2>

    <!-- Alerta de error de BD -->
    <c:if test="${not empty dbError}">
        <div class="alert alert-danger">
            <i class="bi bi-exclamation-triangle-fill"></i>
            <strong>No se pudo conectar a la base de datos.</strong> ${dbError}<br>
            Verifica que MySQL este corriendo en el puerto 3306 y que la base de datos <em>flores_lulu</em> exista.
        </div>
    </c:if>

    <!-- Tarjetas resumen -->
    <div class="row g-4 mb-4">
        <div class="col-sm-6 col-xl-3">
            <div class="card card-stat p-3 text-white" style="background:linear-gradient(135deg,#a83260,#d04080);">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <p class="mb-1 small text-uppercase opacity-75">Productos</p>
                        <div class="display-6">${totalProductos}</div>
                    </div>
                    <i class="bi bi-box-seam fs-1 opacity-50"></i>
                </div>
                <a href="${pageContext.request.contextPath}/productos" class="text-white-50 small mt-2 d-block">Ver productos &rarr;</a>
            </div>
        </div>
        <div class="col-sm-6 col-xl-3">
            <div class="card card-stat p-3 text-white" style="background:linear-gradient(135deg,#1a6fbf,#2e9ede);">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <p class="mb-1 small text-uppercase opacity-75">Clientes</p>
                        <div class="display-6">${totalClientes}</div>
                    </div>
                    <i class="bi bi-people-fill fs-1 opacity-50"></i>
                </div>
                <a href="${pageContext.request.contextPath}/clientes" class="text-white-50 small mt-2 d-block">Ver clientes &rarr;</a>
            </div>
        </div>
        <div class="col-sm-6 col-xl-3">
            <div class="card card-stat p-3 text-white" style="background:linear-gradient(135deg,#1e8a4a,#27ae60);">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <p class="mb-1 small text-uppercase opacity-75">Ventas Hoy</p>
                        <div class="display-6">${ventasHoy}</div>
                    </div>
                    <i class="bi bi-cart-check-fill fs-1 opacity-50"></i>
                </div>
                <a href="${pageContext.request.contextPath}/ventas" class="text-white-50 small mt-2 d-block">Ver ventas &rarr;</a>
            </div>
        </div>
        <div class="col-sm-6 col-xl-3">
            <div class="card card-stat p-3 text-white" style="background:linear-gradient(135deg,#c0392b,#e74c3c);">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <p class="mb-1 small text-uppercase opacity-75">Alertas Stock</p>
                        <div class="display-6">${alertasStock}</div>
                    </div>
                    <i class="bi bi-exclamation-triangle-fill fs-1 opacity-50"></i>
                </div>
                <a href="${pageContext.request.contextPath}/productos" class="text-white-50 small mt-2 d-block">Ver inventario &rarr;</a>
            </div>
        </div>
    </div>

    <!-- Monto ventas hoy y accesos rapidos -->
    <div class="row g-4">
        <!-- Monto hoy -->
        <div class="col-lg-4">
            <div class="card card-stat p-4 h-100">
                <h5 class="text-muted mb-1">Ingresos de Hoy</h5>
                <div class="display-5 fw-bold text-success">
                    $<fmt:formatNumber value="${montoHoy}" pattern="#,##0.00"/>
                </div>
                <p class="text-muted mt-2 small">Total acumulado en ventas del dia</p>
                <a href="${pageContext.request.contextPath}/ventas?action=nueva"
                   class="btn btn-success mt-2">
                    <i class="bi bi-plus-circle"></i> Nueva Venta
                </a>
            </div>
        </div>

        <!-- Alertas bajo stock -->
        <div class="col-lg-8">
            <div class="card card-stat p-4 h-100">
                <h5 class="fw-bold mb-3"><i class="bi bi-exclamation-triangle text-warning"></i> Alertas de Bajo Stock</h5>
                <c:choose>
                    <c:when test="${empty bajoStock}">
                        <p class="text-success"><i class="bi bi-check-circle-fill"></i> Todos los productos tienen stock suficiente.</p>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-sm table-hover">
                                <thead class="table-warning">
                                    <tr>
                                        <th>Producto</th>
                                        <th>Tipo</th>
                                        <th class="text-center">Stock Actual</th>
                                        <th class="text-center">Stock Minimo</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="p" items="${bajoStock}">
                                        <tr>
                                            <td><a href="${pageContext.request.contextPath}/productos?action=editar&id=${p.id}">${p.nombre}</a></td>
                                            <td>${p.tipo}</td>
                                            <td class="text-center">
                                                <span class="badge ${p.stock == 0 ? 'bg-danger' : 'bg-warning text-dark'}">${p.stock}</span>
                                            </td>
                                            <td class="text-center text-muted">${p.stockMinimo}</td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <!-- Accesos rapidos -->
    <div class="row g-3 mt-2">
        <div class="col-12"><h5 class="fw-bold text-muted">Accesos Rapidos</h5></div>
        <div class="col-auto">
            <a href="${pageContext.request.contextPath}/productos?action=nuevo" class="btn btn-outline-danger">
                <i class="bi bi-flower1"></i> Nuevo Producto
            </a>
        </div>
        <div class="col-auto">
            <a href="${pageContext.request.contextPath}/clientes?action=nuevo" class="btn btn-outline-primary">
                <i class="bi bi-person-plus"></i> Nuevo Cliente
            </a>
        </div>
        <div class="col-auto">
            <a href="${pageContext.request.contextPath}/ventas?action=nueva" class="btn btn-outline-success">
                <i class="bi bi-cart-plus"></i> Registrar Venta
            </a>
        </div>
        <div class="col-auto">
            <a href="${pageContext.request.contextPath}/reportes" class="btn btn-outline-secondary">
                <i class="bi bi-bar-chart-line"></i> Ver Reportes
            </a>
        </div>
    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
