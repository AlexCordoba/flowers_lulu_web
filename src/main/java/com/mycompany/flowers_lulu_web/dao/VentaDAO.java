package com.mycompany.flowers_lulu_web.dao;

import com.mycompany.flowers_lulu_web.model.DetalleVenta;
import com.mycompany.flowers_lulu_web.model.Venta;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO para operaciones sobre ventas y detalle_ventas.
 */
public class VentaDAO {

    private final ProductoDAO productoDAO = new ProductoDAO();

    // -------------------------------------------------------------------
    // Registrar una venta completa (transaccional)
    // -------------------------------------------------------------------
    public int registrarVenta(Venta venta, List<DetalleVenta> detalles) throws SQLException {
        String sqlVenta   = "INSERT INTO ventas (id_cliente, subtotal, descuento, total, metodo_pago, estado, notas) " +
                            "VALUES (?, ?, ?, ?, ?, ?, ?)";
        String sqlDetalle = "INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario, subtotal) " +
                            "VALUES (?, ?, ?, ?, ?)";

        try (Connection con = ConexionDB.getConexion()) {
            con.setAutoCommit(false);
            try {
                int idVenta;
                // Insertar cabecera de venta
                try (PreparedStatement ps = con.prepareStatement(sqlVenta, Statement.RETURN_GENERATED_KEYS)) {
                    if (venta.getIdCliente() > 0) {
                        ps.setInt(1, venta.getIdCliente());
                    } else {
                        ps.setNull(1, Types.INTEGER);
                    }
                    ps.setBigDecimal(2, venta.getSubtotal());
                    ps.setBigDecimal(3, venta.getDescuento());
                    ps.setBigDecimal(4, venta.getTotal());
                    ps.setString(5, venta.getMetodoPago());
                    ps.setString(6, venta.getEstado());
                    ps.setString(7, venta.getNotas());
                    ps.executeUpdate();
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        keys.next();
                        idVenta = keys.getInt(1);
                    }
                }

                // Insertar detalles y reducir stock
                try (PreparedStatement ps = con.prepareStatement(sqlDetalle)) {
                    for (DetalleVenta d : detalles) {
                        ps.setInt(1, idVenta);
                        ps.setInt(2, d.getIdProducto());
                        ps.setInt(3, d.getCantidad());
                        ps.setBigDecimal(4, d.getPrecioUnitario());
                        ps.setBigDecimal(5, d.getSubtotal());
                        ps.addBatch();

                        // Reducir stock con validacion
                        boolean ok = productoDAO.reducirStock(con, d.getIdProducto(), d.getCantidad());
                        if (!ok) {
                            throw new SQLException("Stock insuficiente para el producto ID: " + d.getIdProducto());
                        }
                    }
                    ps.executeBatch();
                }

                con.commit();
                return idVenta;

            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    // -------------------------------------------------------------------
    // Listar todas las ventas (con nombre de cliente)
    // -------------------------------------------------------------------
    public List<Venta> listarTodas() throws SQLException {
        List<Venta> lista = new ArrayList<>();
        String sql = "SELECT v.*, COALESCE(c.nombre, 'Consumidor Final') AS nombre_cliente " +
                     "FROM ventas v LEFT JOIN clientes c ON v.id_cliente = c.id " +
                     "ORDER BY v.fecha DESC";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapearVenta(rs));
        }
        return lista;
    }

    // -------------------------------------------------------------------
    // Obtener venta por ID con sus detalles
    // -------------------------------------------------------------------
    public Venta obtenerPorId(int id) throws SQLException {
        String sqlVenta   = "SELECT v.*, COALESCE(c.nombre, 'Consumidor Final') AS nombre_cliente " +
                            "FROM ventas v LEFT JOIN clientes c ON v.id_cliente = c.id WHERE v.id = ?";
        String sqlDetalle = "SELECT dv.*, p.nombre AS nombre_producto " +
                            "FROM detalle_ventas dv JOIN productos p ON dv.id_producto = p.id " +
                            "WHERE dv.id_venta = ?";

        Venta venta = null;
        try (Connection con = ConexionDB.getConexion()) {
            try (PreparedStatement ps = con.prepareStatement(sqlVenta)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) venta = mapearVenta(rs);
                }
            }
            if (venta != null) {
                try (PreparedStatement ps = con.prepareStatement(sqlDetalle)) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) venta.getDetalles().add(mapearDetalle(rs));
                    }
                }
            }
        }
        return venta;
    }

    // -------------------------------------------------------------------
    // Total de ventas del dia actual
    // -------------------------------------------------------------------
    public BigDecimal totalVentasHoy() throws SQLException {
        String sql = "SELECT COALESCE(SUM(total), 0) FROM ventas WHERE DATE(fecha) = CURDATE()";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getBigDecimal(1);
        }
        return BigDecimal.ZERO;
    }

    // -------------------------------------------------------------------
    // Cantidad de ventas del dia actual
    // -------------------------------------------------------------------
    public int cantidadVentasHoy() throws SQLException {
        String sql = "SELECT COUNT(*) FROM ventas WHERE DATE(fecha) = CURDATE()";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    // -------------------------------------------------------------------
    // Top productos mas vendidos
    // -------------------------------------------------------------------
    public List<Map<String, Object>> topProductosMasVendidos(int limite) throws SQLException {
        List<Map<String, Object>> resultado = new ArrayList<>();
        String sql = "SELECT p.nombre, SUM(dv.cantidad) AS total_vendido, SUM(dv.subtotal) AS total_ingresos " +
                     "FROM detalle_ventas dv JOIN productos p ON dv.id_producto = p.id " +
                     "GROUP BY p.id, p.nombre ORDER BY total_vendido DESC LIMIT ?";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> fila = new LinkedHashMap<>();
                    fila.put("nombre",          rs.getString("nombre"));
                    fila.put("totalVendido",     rs.getInt("total_vendido"));
                    fila.put("totalIngresos",    rs.getBigDecimal("total_ingresos"));
                    resultado.add(fila);
                }
            }
        }
        return resultado;
    }

    // -------------------------------------------------------------------
    // Reporte de ventas por rango de fechas
    // -------------------------------------------------------------------
    public List<Venta> ventasPorFecha(String desde, String hasta) throws SQLException {
        List<Venta> lista = new ArrayList<>();
        String sql = "SELECT v.*, COALESCE(c.nombre, 'Consumidor Final') AS nombre_cliente " +
                     "FROM ventas v LEFT JOIN clientes c ON v.id_cliente = c.id " +
                     "WHERE DATE(v.fecha) BETWEEN ? AND ? ORDER BY v.fecha DESC";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, desde);
            ps.setString(2, hasta);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapearVenta(rs));
            }
        }
        return lista;
    }

    // -------------------------------------------------------------------
    // Mapeos ResultSet
    // -------------------------------------------------------------------
    private Venta mapearVenta(ResultSet rs) throws SQLException {
        Venta v = new Venta();
        v.setId(rs.getInt("id"));
        v.setIdCliente(rs.getInt("id_cliente"));
        v.setNombreCliente(rs.getString("nombre_cliente"));
        Timestamp ts = rs.getTimestamp("fecha");
        if (ts != null) v.setFecha(ts.toLocalDateTime());
        v.setSubtotal(rs.getBigDecimal("subtotal"));
        v.setDescuento(rs.getBigDecimal("descuento"));
        v.setTotal(rs.getBigDecimal("total"));
        v.setMetodoPago(rs.getString("metodo_pago"));
        v.setEstado(rs.getString("estado"));
        v.setNotas(rs.getString("notas"));
        return v;
    }

    private DetalleVenta mapearDetalle(ResultSet rs) throws SQLException {
        DetalleVenta d = new DetalleVenta();
        d.setId(rs.getInt("id"));
        d.setIdVenta(rs.getInt("id_venta"));
        d.setIdProducto(rs.getInt("id_producto"));
        d.setNombreProducto(rs.getString("nombre_producto"));
        d.setCantidad(rs.getInt("cantidad"));
        d.setPrecioUnitario(rs.getBigDecimal("precio_unitario"));
        d.setSubtotal(rs.getBigDecimal("subtotal"));
        return d;
    }
}
