package com.mycompany.flowers_lulu_web.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Utilidad para obtener conexiones JDBC a la base de datos flores_lulu.
 * Cambia USUARIO y CONTRASENA segun tu configuracion local.
 */
public class ConexionDB {

    private static final String URL =
        "jdbc:mysql://localhost:3306/flores_lulu_web" +
        "?useSSL=false&serverTimezone=America/Bogota&allowPublicKeyRetrieval=true&characterEncoding=UTF-8";

    // --- Ajusta estas credenciales segun tu entorno ---
    private static final String USUARIO   = "root";
    private static final String CONTRASENA = "";
    // --------------------------------------------------

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("Driver MySQL no encontrado: " + e.getMessage());
        }
    }

    /** Retorna una nueva conexion al pool. Usar siempre en try-with-resources. */
    public static Connection getConexion() throws SQLException {
        return DriverManager.getConnection(URL, USUARIO, CONTRASENA);
    }

    private ConexionDB() {}
}
