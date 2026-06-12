package com.mycompany.flowers_lulu_web.servlet;

import com.mycompany.flowers_lulu_web.dao.ClienteDAO;
import com.mycompany.flowers_lulu_web.model.Cliente;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

/**
 * Servlet que gestiona el CRUD de clientes.
 * GET  /clientes?action=list|nuevo|editar|eliminar
 * POST /clientes?action=guardar
 */
@WebServlet(name = "ClienteServlet", urlPatterns = {"/clientes"})
public class ClienteServlet extends HttpServlet {

    private final ClienteDAO dao = new ClienteDAO();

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
                case "nuevo"    -> mostrarFormulario(request, response, new Cliente());
                case "editar"   -> cargarEdicion(request, response);
                case "eliminar" -> eliminar(request, response);
                default         -> listar(request, response);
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
        List<Cliente> clientes = dao.listarTodos();
        req.setAttribute("clientes", clientes);
        req.getRequestDispatcher("/WEB-INF/jsp/clientes/lista.jsp").forward(req, res);
    }

    private void mostrarFormulario(HttpServletRequest req, HttpServletResponse res, Cliente cliente)
            throws ServletException, IOException {
        req.setAttribute("cliente", cliente);
        req.getRequestDispatcher("/WEB-INF/jsp/clientes/formulario.jsp").forward(req, res);
    }

    private void cargarEdicion(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Cliente cliente = dao.obtenerPorId(id);
        if (cliente == null) {
            res.sendRedirect(req.getContextPath() + "/clientes");
            return;
        }
        mostrarFormulario(req, res, cliente);
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        dao.eliminar(id);
        res.sendRedirect(req.getContextPath() + "/clientes?mensaje=Cliente+eliminado+correctamente");
    }

    // -------------------------------------------------------
    // Accion POST: guardar
    // -------------------------------------------------------
    private void guardar(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {

        int id = Integer.parseInt(req.getParameter("id"));

        Cliente c = new Cliente();
        c.setId(id);
        c.setNombre(req.getParameter("nombre").trim());
        c.setEmail(req.getParameter("email"));
        c.setTelefono(req.getParameter("telefono"));
        c.setDireccion(req.getParameter("direccion"));

        String fechaStr = req.getParameter("fechaCumpleanos");
        if (fechaStr != null && !fechaStr.isBlank()) {
            c.setFechaCumpleanos(LocalDate.parse(fechaStr));
        }

        String mensaje;
        if (id == 0) {
            dao.insertar(c);
            mensaje = "Cliente+registrado+correctamente";
        } else {
            dao.actualizar(c);
            mensaje = "Cliente+actualizado+correctamente";
        }
        res.sendRedirect(req.getContextPath() + "/clientes?mensaje=" + mensaje);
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
