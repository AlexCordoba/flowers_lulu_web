<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Nueva Venta - Floristeria Lulu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body { background-color: #fdf6f8; }
        #tablaDetalles tbody tr td { vertical-align: middle; }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/jsp/nav.jsp" %>

<div class="container-fluid py-4 px-4">

    <div class="d-flex align-items-center mb-4">
        <a href="${pageContext.request.contextPath}/ventas" class="btn btn-link text-decoration-none text-dark me-2">
            <i class="bi bi-arrow-left fs-5"></i>
        </a>
        <h2 class="fw-bold mb-0">Registrar Nueva Venta</h2>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill"></i> ${error}</div>
    </c:if>

    <%-- Pasamos los precios de productos como JSON para usarlos en JS --%>
    <script>
        const productosData = {
            <c:forEach var="p" items="${productos}" varStatus="s">
            "${p.id}": { nombre: "${p.nombre}", precio: ${p.precioVenta}, stock: ${p.stock} }<c:if test="${!s.last}">,</c:if>
            </c:forEach>
        };
    </script>

    <form action="${pageContext.request.contextPath}/ventas" method="post" id="formVenta" novalidate>

        <div class="row g-4">

            <!-- Panel izquierdo: cabecera de venta -->
            <div class="col-lg-4">
                <div class="card border-0 shadow-sm h-100">
                    <div class="card-header fw-bold" style="background:#1e8a4a; color:white;">
                        Datos de la Venta
                    </div>
                    <div class="card-body">

                        <!-- Cliente -->
                        <div class="mb-3">
                            <label for="idCliente" class="form-label fw-semibold">Cliente</label>
                            <select id="idCliente" name="idCliente" class="form-select">
                                <option value="">Consumidor Final</option>
                                <c:forEach var="c" items="${clientes}">
                                    <option value="${c.id}">${c.nombre}</option>
                                </c:forEach>
                            </select>
                        </div>

                        <!-- Metodo de pago -->
                        <div class="mb-3">
                            <label for="metodoPago" class="form-label fw-semibold">Metodo de Pago <span class="text-danger">*</span></label>
                            <select id="metodoPago" name="metodoPago" class="form-select" required>
                                <option value="efectivo">Efectivo</option>
                                <option value="tarjeta_credito">Tarjeta de Credito</option>
                                <option value="tarjeta_debito">Tarjeta de Debito</option>
                                <option value="transferencia">Transferencia Bancaria</option>
                                <option value="nequi">Nequi / Daviplata</option>
                            </select>
                        </div>

                        <!-- Descuento -->
                        <div class="mb-3">
                            <label for="descuento" class="form-label fw-semibold">Descuento ($)</label>
                            <div class="input-group">
                                <span class="input-group-text">$</span>
                                <input type="number" id="descuento" name="descuento" class="form-control"
                                       value="0" min="0" step="0.01" oninput="actualizarTotales()">
                            </div>
                        </div>

                        <!-- Notas -->
                        <div class="mb-3">
                            <label for="notas" class="form-label fw-semibold">Notas</label>
                            <textarea id="notas" name="notas" class="form-control" rows="2"
                                      placeholder="Observaciones opcionales"></textarea>
                        </div>

                        <!-- Resumen de totales -->
                        <hr>
                        <div class="d-flex justify-content-between">
                            <span class="text-muted">Subtotal:</span>
                            <strong id="lblSubtotal">$0.00</strong>
                        </div>
                        <div class="d-flex justify-content-between text-danger">
                            <span>Descuento:</span>
                            <strong id="lblDescuento">-$0.00</strong>
                        </div>
                        <div class="d-flex justify-content-between fs-5 mt-2">
                            <strong>TOTAL:</strong>
                            <strong class="text-success" id="lblTotal">$0.00</strong>
                        </div>

                        <button type="submit" class="btn w-100 mt-3 text-white" style="background:#1e8a4a;"
                                onclick="return validarFormulario()">
                            <i class="bi bi-bag-check-fill"></i> Confirmar Venta
                        </button>
                    </div>
                </div>
            </div>

            <!-- Panel derecho: productos de la venta -->
            <div class="col-lg-8">
                <div class="card border-0 shadow-sm">
                    <div class="card-header d-flex justify-content-between align-items-center fw-bold"
                         style="background:#1e8a4a; color:white;">
                        <span>Productos de la Venta</span>
                        <button type="button" class="btn btn-light btn-sm" onclick="agregarFila()">
                            <i class="bi bi-plus-lg"></i> Agregar Producto
                        </button>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table align-middle mb-0" id="tablaDetalles">
                                <thead class="table-light">
                                    <tr>
                                        <th style="width:40%">Producto</th>
                                        <th style="width:15%" class="text-center">Cant.</th>
                                        <th style="width:20%" class="text-end">Precio Unit.</th>
                                        <th style="width:20%" class="text-end">Subtotal</th>
                                        <th style="width:5%"></th>
                                    </tr>
                                </thead>
                                <tbody id="cuerpoDetalles">
                                    <!-- filas dinamicas por JavaScript -->
                                </tbody>
                                <tfoot>
                                    <tr>
                                        <td colspan="5" class="text-center text-muted small py-2" id="mensajeVacio">
                                            Haz clic en "Agregar Producto" para comenzar.
                                        </td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </form>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    let filaIdx = 0;

    function agregarFila() {
        document.getElementById('mensajeVacio').style.display = 'none';
        const tbody = document.getElementById('cuerpoDetalles');
        const idx   = filaIdx++;

        // Construir opciones del select de productos
        let opciones = '<option value="">-- Seleccione --</option>';
        for (const [id, prod] of Object.entries(productosData)) {
            opciones += `<option value="${id}" data-precio="${prod.precio}" data-stock="${prod.stock}">${prod.nombre} (stock: ${prod.stock})</option>`;
        }

        const tr = document.createElement('tr');
        tr.id = 'fila_' + idx;
        tr.innerHTML = `
            <td>
                <select name="productoId" class="form-select form-select-sm" required
                        onchange="onProductoChange(this, ${idx})">
                    ${opciones}
                </select>
            </td>
            <td>
                <input type="number" name="cantidad" id="cant_${idx}"
                       class="form-control form-control-sm text-center"
                       value="1" min="1" required oninput="calcularFila(${idx})">
            </td>
            <td class="text-end">
                <input type="text" id="precio_${idx}" class="form-control form-control-sm text-end"
                       value="0.00" readonly style="background:#f8f9fa;">
            </td>
            <td class="text-end fw-bold" id="sub_${idx}">$0.00</td>
            <td>
                <button type="button" class="btn btn-sm btn-outline-danger" onclick="eliminarFila(${idx})">
                    <i class="bi bi-x-lg"></i>
                </button>
            </td>
        `;
        tbody.appendChild(tr);
    }

    function onProductoChange(sel, idx) {
        const opt    = sel.options[sel.selectedIndex];
        const precio = opt.dataset.precio || '0';
        const stock  = parseInt(opt.dataset.stock || '0');
        document.getElementById('precio_' + idx).value = parseFloat(precio).toFixed(2);
        const cantInput = document.getElementById('cant_' + idx);
        cantInput.max   = stock;
        calcularFila(idx);
    }

    function calcularFila(idx) {
        const cant   = parseFloat(document.getElementById('cant_'   + idx).value) || 0;
        const precio = parseFloat(document.getElementById('precio_' + idx).value) || 0;
        const sub    = cant * precio;
        document.getElementById('sub_' + idx).textContent = '$' + sub.toFixed(2).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
        actualizarTotales();
    }

    function eliminarFila(idx) {
        const fila = document.getElementById('fila_' + idx);
        if (fila) fila.remove();
        actualizarTotales();
        if (document.getElementById('cuerpoDetalles').children.length === 0) {
            document.getElementById('mensajeVacio').style.display = '';
        }
    }

    function actualizarTotales() {
        let subtotal = 0;
        document.querySelectorAll('#cuerpoDetalles tr').forEach(tr => {
            const subCell = tr.querySelector('td:nth-child(4)');
            if (subCell) {
                const val = parseFloat(subCell.textContent.replace(/[$,]/g, '')) || 0;
                subtotal += val;
            }
        });
        const descuento = parseFloat(document.getElementById('descuento').value) || 0;
        const total     = Math.max(subtotal - descuento, 0);
        const fmt = n => '$' + n.toFixed(2).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
        document.getElementById('lblSubtotal').textContent  = fmt(subtotal);
        document.getElementById('lblDescuento').textContent = '-' + fmt(descuento);
        document.getElementById('lblTotal').textContent     = fmt(total);
    }

    function validarFormulario() {
        const filas = document.querySelectorAll('#cuerpoDetalles tr');
        if (filas.length === 0) {
            alert('Debe agregar al menos un producto a la venta.');
            return false;
        }
        for (const fila of filas) {
            const sel  = fila.querySelector('select[name="productoId"]');
            const cant = fila.querySelector('input[name="cantidad"]');
            if (!sel.value) {
                alert('Seleccione un producto en cada fila.');
                sel.focus();
                return false;
            }
            if (parseInt(cant.value) <= 0) {
                alert('La cantidad debe ser mayor a 0.');
                cant.focus();
                return false;
            }
        }
        return true;
    }
</script>
</body>
</html>
