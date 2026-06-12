<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${producto.id == 0 ? 'Nuevo' : 'Editar'} Producto - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>body { background-color: #fdf6f8; }</style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container py-4" style="max-width:700px;">

    <div class="d-flex align-items-center mb-4">
        <a href="${pageContext.request.contextPath}/productos" class="btn btn-link text-decoration-none text-dark me-2">
            <i class="bi bi-arrow-left fs-5"></i>
        </a>
        <h2 class="fw-bold mb-0">
            ${producto.id == 0 ? 'Registrar Nuevo Producto' : 'Editar Producto'}
        </h2>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-body p-4">

            <!-- Metodo POST con hidden para indicar accion -->
            <form action="${pageContext.request.contextPath}/productos" method="post" novalidate id="formProducto">
                <input type="hidden" name="action" value="guardar">
                <input type="hidden" name="id"     value="${producto.id}">

                <div class="row g-3">

                    <!-- Nombre -->
                    <div class="col-12">
                        <label for="nombre" class="form-label fw-semibold">Nombre del Producto <span class="text-danger">*</span></label>
                        <input type="text" id="nombre" name="nombre" class="form-control"
                               value="${producto.nombre}" required maxlength="100"
                               placeholder="Ej: Rosa Roja Premium">
                        <div class="invalid-feedback">El nombre es obligatorio.</div>
                    </div>

                    <!-- Tipo -->
                    <div class="col-md-6">
                        <label for="tipo" class="form-label fw-semibold">Tipo <span class="text-danger">*</span></label>
                        <select id="tipo" name="tipo" class="form-select" required>
                            <option value="">-- Seleccione --</option>
                            <c:set var="tipos" value="Flor,Planta,Arreglo,Accesorio,Otro"/>
                            <c:forTokens var="t" items="${tipos}" delims=",">
                                <option value="${t}" ${producto.tipo == t ? 'selected' : ''}>${t}</option>
                            </c:forTokens>
                        </select>
                        <div class="invalid-feedback">Seleccione un tipo.</div>
                    </div>

                    <!-- Descripcion -->
                    <div class="col-12">
                        <label for="descripcion" class="form-label fw-semibold">Descripcion</label>
                        <textarea id="descripcion" name="descripcion" class="form-control" rows="2"
                                  placeholder="Descripcion opcional del producto">${producto.descripcion}</textarea>
                    </div>

                    <!-- Precios -->
                    <div class="col-md-6">
                        <label for="precioCosto" class="form-label fw-semibold">Precio de Costo ($) <span class="text-danger">*</span></label>
                        <div class="input-group">
                            <span class="input-group-text">$</span>
                            <input type="number" id="precioCosto" name="precioCosto" class="form-control"
                                   value="${producto.precioCosto}" step="0.01" min="0" required
                                   placeholder="0.00" oninput="calcularMargen()">
                        </div>
                        <div class="invalid-feedback">Ingrese el precio de costo.</div>
                    </div>

                    <div class="col-md-6">
                        <label for="precioVenta" class="form-label fw-semibold">Precio de Venta ($) <span class="text-danger">*</span></label>
                        <div class="input-group">
                            <span class="input-group-text">$</span>
                            <input type="number" id="precioVenta" name="precioVenta" class="form-control"
                                   value="${producto.precioVenta}" step="0.01" min="0" required
                                   placeholder="0.00" oninput="calcularMargen()">
                        </div>
                        <div class="invalid-feedback">Ingrese el precio de venta.</div>
                    </div>

                    <!-- Margen calculado -->
                    <div class="col-12">
                        <div class="alert alert-info py-2 mb-0" id="margenInfo" style="display:none;">
                            <i class="bi bi-graph-up-arrow"></i>
                            Margen de utilidad: <strong id="margenValor">0%</strong>
                        </div>
                    </div>

                    <!-- Stock -->
                    <div class="col-md-6">
                        <label for="stock" class="form-label fw-semibold">Stock Actual <span class="text-danger">*</span></label>
                        <input type="number" id="stock" name="stock" class="form-control"
                               value="${producto.stock}" min="0" required placeholder="0">
                        <div class="invalid-feedback">Ingrese el stock disponible.</div>
                    </div>

                    <div class="col-md-6">
                        <label for="stockMinimo" class="form-label fw-semibold">Stock Minimo <span class="text-danger">*</span></label>
                        <input type="number" id="stockMinimo" name="stockMinimo" class="form-control"
                               value="${producto.stockMinimo == 0 ? 5 : producto.stockMinimo}" min="0" required>
                        <div class="form-text">Umbral para alertas de bajo stock.</div>
                    </div>

                </div><!-- /row -->

                <hr class="my-4">

                <div class="d-flex gap-2">
                    <button type="submit" class="btn text-white px-4" style="background:#a83260;">
                        <i class="bi bi-save2"></i>
                        ${producto.id == 0 ? 'Registrar Producto' : 'Guardar Cambios'}
                    </button>
                    <a href="${pageContext.request.contextPath}/productos" class="btn btn-outline-secondary">
                        Cancelar
                    </a>
                </div>

            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // Validacion Bootstrap
    (function() {
        'use strict';
        document.getElementById('formProducto').addEventListener('submit', function(e) {
            if (!this.checkValidity()) {
                e.preventDefault();
                e.stopPropagation();
            }
            this.classList.add('was-validated');
        });
    })();

    // Calculo automatico del margen de utilidad
    function calcularMargen() {
        const costo  = parseFloat(document.getElementById('precioCosto').value) || 0;
        const venta  = parseFloat(document.getElementById('precioVenta').value) || 0;
        const info   = document.getElementById('margenInfo');
        const span   = document.getElementById('margenValor');

        if (costo > 0 && venta > 0) {
            const margen = ((venta - costo) / costo * 100).toFixed(2);
            span.textContent = margen + '%';
            info.style.display = 'block';
            info.className = 'alert py-2 mb-0 ' + (margen >= 0 ? 'alert-info' : 'alert-danger');
        } else {
            info.style.display = 'none';
        }
    }

    // Calcular margen al cargar si hay valores existentes
    window.addEventListener('load', calcularMargen);
</script>
</body>
</html>
