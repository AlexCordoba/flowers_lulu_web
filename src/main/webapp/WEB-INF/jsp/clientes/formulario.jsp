<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${cliente.id == 0 ? 'Nuevo' : 'Editar'} Cliente - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>body { background-color: #fdf6f8; }</style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container py-4" style="max-width:650px;">

    <div class="d-flex align-items-center mb-4">
        <a href="${pageContext.request.contextPath}/clientes" class="btn btn-link text-decoration-none text-dark me-2">
            <i class="bi bi-arrow-left fs-5"></i>
        </a>
        <h2 class="fw-bold mb-0">
            ${cliente.id == 0 ? 'Registrar Nuevo Cliente' : 'Editar Cliente'}
        </h2>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-body p-4">

            <form action="${pageContext.request.contextPath}/clientes" method="post" novalidate id="formCliente">
                <input type="hidden" name="action" value="guardar">
                <input type="hidden" name="id"     value="${cliente.id}">

                <div class="row g-3">

                    <!-- Nombre -->
                    <div class="col-12">
                        <label for="nombre" class="form-label fw-semibold">Nombre Completo <span class="text-danger">*</span></label>
                        <input type="text" id="nombre" name="nombre" class="form-control"
                               value="${cliente.nombre}" required maxlength="100"
                               placeholder="Ej: Maria Gonzalez">
                        <div class="invalid-feedback">El nombre es obligatorio.</div>
                    </div>

                    <!-- Email -->
                    <div class="col-md-6">
                        <label for="email" class="form-label fw-semibold">Email</label>
                        <input type="email" id="email" name="email" class="form-control"
                               value="${cliente.email}" placeholder="correo@ejemplo.com">
                    </div>

                    <!-- Telefono -->
                    <div class="col-md-6">
                        <label for="telefono" class="form-label fw-semibold">Telefono</label>
                        <input type="tel" id="telefono" name="telefono" class="form-control"
                               value="${cliente.telefono}" placeholder="Ej: 3001234567" maxlength="20">
                    </div>

                    <!-- Direccion -->
                    <div class="col-12">
                        <label for="direccion" class="form-label fw-semibold">Direccion</label>
                        <textarea id="direccion" name="direccion" class="form-control" rows="2"
                                  placeholder="Calle, Carrera, Barrio...">${cliente.direccion}</textarea>
                    </div>

                    <!-- Fecha cumpleanos -->
                    <div class="col-md-6">
                        <label for="fechaCumpleanos" class="form-label fw-semibold">Fecha de Cumpleanos</label>
                        <input type="date" id="fechaCumpleanos" name="fechaCumpleanos" class="form-control"
                               value="${cliente.fechaCumpleanos}">
                        <div class="form-text">Opcional. Se usara para recordatorios.</div>
                    </div>

                </div>

                <hr class="my-4">

                <div class="d-flex gap-2">
                    <button type="submit" class="btn text-white px-4" style="background:#1a6fbf;">
                        <i class="bi bi-save2"></i>
                        ${cliente.id == 0 ? 'Registrar Cliente' : 'Guardar Cambios'}
                    </button>
                    <a href="${pageContext.request.contextPath}/clientes" class="btn btn-outline-secondary">
                        Cancelar
                    </a>
                </div>

            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    (function() {
        'use strict';
        document.getElementById('formCliente').addEventListener('submit', function(e) {
            if (!this.checkValidity()) {
                e.preventDefault();
                e.stopPropagation();
            }
            this.classList.add('was-validated');
        });
    })();
</script>
</body>
</html>
