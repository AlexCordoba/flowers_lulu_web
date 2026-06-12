package com.mycompany.flowers_lulu_web.servlet;

import com.mycompany.flowers_lulu_web.dao.ClienteDAO;
import com.mycompany.flowers_lulu_web.dao.ProductoDAO;
import com.mycompany.flowers_lulu_web.dao.VentaDAO;
import com.mycompany.flowers_lulu_web.model.Cliente;
import com.mycompany.flowers_lulu_web.model.DetalleVenta;
import com.mycompany.flowers_lulu_web.model.Producto;
import com.mycompany.flowers_lulu_web.model.Venta;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Servlet para registro y consulta de ventas.
 * GET  /ventas?action=list|nueva|ver
 * POST /ventas  (registrar nueva venta)
 */
@WebServlet(name = "VentaServlet", urlPatterns = {"/ventas"})
public class VentaServlet extends HttpServlet {

    private final VentaDAO    ventaDAO    = new VentaDAO();
    private final ProductoDAO productoDAO = new ProductoDAO();
    private final ClienteDAO  clienteDAO  = new ClienteDAO();

    // -------------------------------------------------------
    // GET
    // -------------------------------------------------------
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {
                case "nueva" -> mostrarFormularioNueva(request, response);
                case "ver"   -> verDetalle(request, response);
                default      -> listar(request, response);
            }
        } catch (SQLException e) {
            manejarError(request, response, e);
        }
    }

    // -------------------------------------------------------
    // POST: registrar nueva venta
    // -------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        try {
            registrarVenta(request, response);
        } catch (SQLException e) {
            manejarError(request, response, e);
        }
    }

    // -------------------------------------------------------
    // Acciones GET
    // -------------------------------------------------------
    private void listar(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        req.setAttribute("ventas", ventaDAO.listarTodas());
        req.getRequestDispatcher("/WEB-INF/jsp/ventas/lista.jsp").forward(req, res);
    }

    private void mostrarFormularioNueva(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        req.setAttribute("productos", productoDAO.listarTodos());
        req.setAttribute("clientes",  clienteDAO.listarTodos());
        req.getRequestDispatcher("/WEB-INF/jsp/ventas/formulario.jsp").forward(req, res);
    }

    private void verDetalle(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Venta venta = ventaDAO.obtenerPorId(id);
        req.setAttribute("venta", venta);
        req.getRequestDispatcher("/WEB-INF/jsp/ventas/detalle.jsp").forward(req, res);
    }

    // -------------------------------------------------------
    // POST: registrar venta con detalles
    // -------------------------------------------------------
    private void registrarVenta(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {

        // Datos de cabecera
        String clienteIdStr = req.getParameter("idCliente");
        int idCliente = (clienteIdStr != null && !clienteIdStr.isBlank()) ? Integer.parseInt(clienteIdStr) : 0;

        String metodoPago = req.getParameter("metodoPago");
        String descuentoStr = req.getParameter("descuento");
        BigDecimal descuento = (descuentoStr != null && !descuentoStr.isBlank())
                ? new BigDecimal(descuentoStr) : BigDecimal.ZERO;
        String notas = req.getParameter("notas");

        // Detalles: arrays de productoId[] y cantidad[]
        String[] productosIds = req.getParameterValues("productoId");
        String[] cantidades   = req.getParameterValues("cantidad");

        if (productosIds == null || productosIds.length == 0) {
            req.setAttribute("error", "Debe agregar al menos un producto a la venta.");
            mostrarFormularioNueva(req, res);
            return;
        }

        List<DetalleVenta> detalles = new ArrayList<>();
        BigDecimal subtotal = BigDecimal.ZERO;

        for (int i = 0; i < productosIds.length; i++) {
            if (productosIds[i].isBlank()) continue;
            int idProducto = Integer.parseInt(productosIds[i]);
            int cantidad   = Integer.parseInt(cantidades[i]);
            if (cantidad <= 0) continue;

            Producto prod = productoDAO.obtenerPorId(idProducto);
            if (prod == null) continue;

            BigDecimal lineaSubtotal = prod.getPrecioVenta().multiply(new BigDecimal(cantidad));

            DetalleVenta d = new DetalleVenta();
            d.setIdProducto(idProducto);
            d.setCantidad(cantidad);
            d.setPrecioUnitario(prod.getPrecioVenta());
            d.setSubtotal(lineaSubtotal);
            detalles.add(d);
            subtotal = subtotal.add(lineaSubtotal);
        }

        if (detalles.isEmpty()) {
            req.setAttribute("error", "Debe agregar al menos un producto valido.");
            mostrarFormularioNueva(req, res);
            return;
        }

        BigDecimal total = subtotal.subtract(descuento);
        if (total.compareTo(BigDecimal.ZERO) < 0) total = BigDecimal.ZERO;

        Venta venta = new Venta();
        venta.setIdCliente(idCliente);
        venta.setMetodoPago(metodoPago);
        venta.setDescuento(descuento);
        venta.setSubtotal(subtotal);
        venta.setTotal(total);
        venta.setNotas(notas);
        venta.setEstado("completada");

        int idVenta = ventaDAO.registrarVenta(venta, detalles);
        res.sendRedirect(req.getContextPath() + "/ventas?action=ver&id=" + idVenta + "&mensaje=Venta+registrada+correctamente");
    }

    // -------------------------------------------------------
    // Manejo de errores
    // -------------------------------------------------------
    private void manejarError(HttpServletRequest req, HttpServletResponse res, Exception e)
            throws ServletException, IOException {
        req.setAttribute("errorMensaje", "Error: " + e.getMessage());
        req.getRequestDispatcher("/WEB-INF/jsp/error.jsp").forward(req, res);
    }
}
