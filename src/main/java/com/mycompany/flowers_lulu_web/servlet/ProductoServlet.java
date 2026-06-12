package com.mycompany.flowers_lulu_web.servlet;

import com.mycompany.flowers_lulu_web.dao.ProductoDAO;
import com.mycompany.flowers_lulu_web.model.Producto;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

/**
 * Servlet que gestiona el CRUD de productos.
 * GET  /productos?action=list|nuevo|editar|eliminar
 * POST /productos?action=guardar
 */
@WebServlet(name = "ProductoServlet", urlPatterns = {"/productos"})
public class ProductoServlet extends HttpServlet {

    private final ProductoDAO dao = new ProductoDAO();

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
                case "nuevo"   -> mostrarFormulario(request, response, new Producto());
                case "editar"  -> cargarEdicion(request, response);
                case "eliminar" -> eliminar(request, response);
                default        -> listar(request, response);
            }
        } catch (SQLException e) {
            manejarError(request, response, e);
        }
    }

    // -------------------------------------------------------
    // POST
    // -------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        try {
            guardar(request, response);
        } catch (SQLException e) {
            manejarError(request, response, e);
        }
    }

    // -------------------------------------------------------
    // Acciones GET
    // -------------------------------------------------------
    private void listar(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        List<Producto> productos  = dao.listarTodos();
        List<Producto> bajoStock  = dao.obtenerBajoStock();
        req.setAttribute("productos", productos);
        req.setAttribute("bajoStock", bajoStock);
        req.getRequestDispatcher("/WEB-INF/jsp/productos/lista.jsp").forward(req, res);
    }

    private void mostrarFormulario(HttpServletRequest req, HttpServletResponse res, Producto producto)
            throws ServletException, IOException {
        req.setAttribute("producto", producto);
        req.getRequestDispatcher("/WEB-INF/jsp/productos/formulario.jsp").forward(req, res);
    }

    private void cargarEdicion(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Producto producto = dao.obtenerPorId(id);
        if (producto == null) {
            res.sendRedirect(req.getContextPath() + "/productos");
            return;
        }
        mostrarFormulario(req, res, producto);
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        dao.eliminar(id);
        res.sendRedirect(req.getContextPath() + "/productos?mensaje=Producto+eliminado+correctamente");
    }

    // -------------------------------------------------------
    // Accion POST: guardar (crear o actualizar)
    // -------------------------------------------------------
    private void guardar(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {

        int id = Integer.parseInt(req.getParameter("id"));

        Producto p = new Producto();
        p.setId(id);
        p.setNombre(req.getParameter("nombre").trim());
        p.setTipo(req.getParameter("tipo").trim());
        p.setDescripcion(req.getParameter("descripcion"));
        p.setPrecioCosto(new BigDecimal(req.getParameter("precioCosto")));
        p.setPrecioVenta(new BigDecimal(req.getParameter("precioVenta")));
        p.setStock(Integer.parseInt(req.getParameter("stock")));
        p.setStockMinimo(Integer.parseInt(req.getParameter("stockMinimo")));

        String mensaje;
        if (id == 0) {
            dao.insertar(p);
            mensaje = "Producto+creado+correctamente";
        } else {
            dao.actualizar(p);
            mensaje = "Producto+actualizado+correctamente";
        }
        res.sendRedirect(req.getContextPath() + "/productos?mensaje=" + mensaje);
    }

    // -------------------------------------------------------
    // Manejo de errores
    // -------------------------------------------------------
    private void manejarError(HttpServletRequest req, HttpServletResponse res, Exception e)
            throws ServletException, IOException {
        req.setAttribute("errorMensaje", "Error de base de datos: " + e.getMessage());
        req.getRequestDispatcher("/WEB-INF/jsp/error.jsp").forward(req, res);
    }
}
