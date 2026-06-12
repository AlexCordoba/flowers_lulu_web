package com.mycompany.flowers_lulu_web.servlet;

import com.mycompany.flowers_lulu_web.dao.ClienteDAO;
import com.mycompany.flowers_lulu_web.dao.ProductoDAO;
import com.mycompany.flowers_lulu_web.dao.VentaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/**
 * Servlet para generacion de reportes.
 * GET /reportes
 */
@WebServlet(name = "ReporteServlet", urlPatterns = {"/reportes"})
public class ReporteServlet extends HttpServlet {

    private final VentaDAO    ventaDAO    = new VentaDAO();
    private final ProductoDAO productoDAO = new ProductoDAO();
    private final ClienteDAO  clienteDAO  = new ClienteDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            cargarReportes(request, response);
        } catch (SQLException e) {
            request.setAttribute("errorMensaje", "Error al generar reportes: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/jsp/error.jsp").forward(request, response);
        }
    }

    /** El reporte tambien puede ser solicitado por POST (filtro de fechas). */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    // -------------------------------------------------------
    private void cargarReportes(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {

        // Rango de fechas (default: ultimo mes)
        DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE;
        String desde = req.getParameter("desde");
        String hasta = req.getParameter("hasta");
        if (desde == null || desde.isBlank()) desde = LocalDate.now().minusMonths(1).format(fmt);
        if (hasta == null || hasta.isBlank()) hasta = LocalDate.now().format(fmt);

        req.setAttribute("desde",              desde);
        req.setAttribute("hasta",              hasta);
        req.setAttribute("ventasPorFecha",     ventaDAO.ventasPorFecha(desde, hasta));
        req.setAttribute("topProductos",       ventaDAO.topProductosMasVendidos(10));
        req.setAttribute("bajoStock",          productoDAO.obtenerBajoStock());
        req.setAttribute("totalProductos",     productoDAO.contarTotal());
        req.setAttribute("totalClientes",      clienteDAO.contarTotal());
        req.setAttribute("totalVentasHoy",     ventaDAO.totalVentasHoy());
        req.setAttribute("cantVentasHoy",      ventaDAO.cantidadVentasHoy());

        req.getRequestDispatcher("/WEB-INF/jsp/reportes/index.jsp").forward(req, res);
    }
}
