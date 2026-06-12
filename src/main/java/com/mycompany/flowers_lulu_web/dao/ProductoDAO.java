package com.mycompany.flowers_lulu_web.dao;

import com.mycompany.flowers_lulu_web.model.Producto;

import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO para operaciones CRUD sobre la tabla productos.
 */
public class ProductoDAO {

    // -------------------------------------------------------------------
    // Listar todos los productos activos
    // -------------------------------------------------------------------
    public List<Producto> listarTodos() throws SQLException {
        List<Producto> lista = new ArrayList<>();
        String sql = "SELECT * FROM productos WHERE activo = 1 ORDER BY nombre";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapear(rs));
            }
        }
        return lista;
    }

    // -------------------------------------------------------------------
    // Obtener producto por ID
    // -------------------------------------------------------------------
    public Producto obtenerPorId(int id) throws SQLException {
        String sql = "SELECT * FROM productos WHERE id = ?";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapear(rs);
            }
        }
        return null;
    }

    // -------------------------------------------------------------------
    // Insertar nuevo producto
    // -------------------------------------------------------------------
    public boolean insertar(Producto p) throws SQLException {
        String sql = "INSERT INTO productos (nombre, tipo, descripcion, precio_costo, precio_venta, stock, stock_minimo) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getTipo());
            ps.setString(3, p.getDescripcion());
            ps.setBigDecimal(4, p.getPrecioCosto());
            ps.setBigDecimal(5, p.getPrecioVenta());
            ps.setInt(6, p.getStock());
            ps.setInt(7, p.getStockMinimo());
            return ps.executeUpdate() > 0;
        }
    }

    // -------------------------------------------------------------------
    // Actualizar producto existente
    // -------------------------------------------------------------------
    public boolean actualizar(Producto p) throws SQLException {
        String sql = "UPDATE productos SET nombre=?, tipo=?, descripcion=?, precio_costo=?, " +
                     "precio_venta=?, stock=?, stock_minimo=? WHERE id=?";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getTipo());
            ps.setString(3, p.getDescripcion());
            ps.setBigDecimal(4, p.getPrecioCosto());
            ps.setBigDecimal(5, p.getPrecioVenta());
            ps.setInt(6, p.getStock());
            ps.setInt(7, p.getStockMinimo());
            ps.setInt(8, p.getId());
            return ps.executeUpdate() > 0;
        }
    }

    // -------------------------------------------------------------------
    // Eliminar (baja logica)
    // -------------------------------------------------------------------
    public boolean eliminar(int id) throws SQLException {
        String sql = "UPDATE productos SET activo = 0 WHERE id = ?";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    // -------------------------------------------------------------------
    // Reducir stock al registrar una venta
    // -------------------------------------------------------------------
    public boolean reducirStock(Connection con, int idProducto, int cantidad) throws SQLException {
        String sql = "UPDATE productos SET stock = stock - ? WHERE id = ? AND stock >= ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cantidad);
            ps.setInt(2, idProducto);
            ps.setInt(3, cantidad);
            return ps.executeUpdate() > 0;
        }
    }

    // -------------------------------------------------------------------
    // Productos con bajo stock (para alertas)
    // -------------------------------------------------------------------
    public List<Producto> obtenerBajoStock() throws SQLException {
        List<Producto> lista = new ArrayList<>();
        String sql = "SELECT * FROM productos WHERE activo = 1 AND stock <= stock_minimo ORDER BY stock ASC";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    // -------------------------------------------------------------------
    // Contar total de productos activos
    // -------------------------------------------------------------------
    public int contarTotal() throws SQLException {
        String sql = "SELECT COUNT(*) FROM productos WHERE activo = 1";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    // -------------------------------------------------------------------
    // Mapeo ResultSet -> Producto
    // -------------------------------------------------------------------
    private Producto mapear(ResultSet rs) throws SQLException {
        Producto p = new Producto();
        p.setId(rs.getInt("id"));
        p.setNombre(rs.getString("nombre"));
        p.setTipo(rs.getString("tipo"));
        p.setDescripcion(rs.getString("descripcion"));
        p.setPrecioCosto(rs.getBigDecimal("precio_costo"));
        p.setPrecioVenta(rs.getBigDecimal("precio_venta"));
        p.setStock(rs.getInt("stock"));
        p.setStockMinimo(rs.getInt("stock_minimo"));
        p.setActivo(rs.getBoolean("activo"));
        Timestamp ts = rs.getTimestamp("fecha_registro");
        if (ts != null) p.setFechaRegistro(ts.toLocalDateTime());
        return p;
    }
}
