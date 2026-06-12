package com.mycompany.flowers_lulu_web.dao;

import com.mycompany.flowers_lulu_web.model.Cliente;

import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO para operaciones CRUD sobre la tabla clientes.
 */
public class ClienteDAO {

    // -------------------------------------------------------------------
    // Listar todos los clientes
    // -------------------------------------------------------------------
    public List<Cliente> listarTodos() throws SQLException {
        List<Cliente> lista = new ArrayList<>();
        String sql = "SELECT * FROM clientes ORDER BY nombre";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    // -------------------------------------------------------------------
    // Obtener cliente por ID
    // -------------------------------------------------------------------
    public Cliente obtenerPorId(int id) throws SQLException {
        String sql = "SELECT * FROM clientes WHERE id = ?";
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
    // Insertar nuevo cliente
    // -------------------------------------------------------------------
    public boolean insertar(Cliente c) throws SQLException {
        String sql = "INSERT INTO clientes (nombre, email, telefono, direccion, fecha_cumpleanos) " +
                     "VALUES (?, ?, ?, ?, ?)";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, c.getNombre());
            ps.setString(2, c.getEmail());
            ps.setString(3, c.getTelefono());
            ps.setString(4, c.getDireccion());
            if (c.getFechaCumpleanos() != null) {
                ps.setDate(5, Date.valueOf(c.getFechaCumpleanos()));
            } else {
                ps.setNull(5, Types.DATE);
            }
            return ps.executeUpdate() > 0;
        }
    }

    // -------------------------------------------------------------------
    // Actualizar cliente
    // -------------------------------------------------------------------
    public boolean actualizar(Cliente c) throws SQLException {
        String sql = "UPDATE clientes SET nombre=?, email=?, telefono=?, direccion=?, fecha_cumpleanos=? " +
                     "WHERE id=?";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, c.getNombre());
            ps.setString(2, c.getEmail());
            ps.setString(3, c.getTelefono());
            ps.setString(4, c.getDireccion());
            if (c.getFechaCumpleanos() != null) {
                ps.setDate(5, Date.valueOf(c.getFechaCumpleanos()));
            } else {
                ps.setNull(5, Types.DATE);
            }
            ps.setInt(6, c.getId());
            return ps.executeUpdate() > 0;
        }
    }

    // -------------------------------------------------------------------
    // Eliminar cliente
    // -------------------------------------------------------------------
    public boolean eliminar(int id) throws SQLException {
        String sql = "DELETE FROM clientes WHERE id = ?";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    // -------------------------------------------------------------------
    // Contar total de clientes
    // -------------------------------------------------------------------
    public int contarTotal() throws SQLException {
        String sql = "SELECT COUNT(*) FROM clientes";
        try (Connection con = ConexionDB.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    // -------------------------------------------------------------------
    // Mapeo ResultSet -> Cliente
    // -------------------------------------------------------------------
    private Cliente mapear(ResultSet rs) throws SQLException {
        Cliente c = new Cliente();
        c.setId(rs.getInt("id"));
        c.setNombre(rs.getString("nombre"));
        c.setEmail(rs.getString("email"));
        c.setTelefono(rs.getString("telefono"));
        c.setDireccion(rs.getString("direccion"));
        Date fechaCumple = rs.getDate("fecha_cumpleanos");
        if (fechaCumple != null) c.setFechaCumpleanos(fechaCumple.toLocalDate());
        Timestamp ts = rs.getTimestamp("fecha_registro");
        if (ts != null) c.setFechaRegistro(ts.toLocalDateTime());
        return c;
    }
}
