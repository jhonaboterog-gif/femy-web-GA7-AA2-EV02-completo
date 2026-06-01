package com.femy.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * ConexionBaseDatos — Singleton JDBC para MySQL.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
public class ConexionBaseDatos {

    private static final String URL     = "jdbc:mysql://localhost:3306/femy?useSSL=false&serverTimezone=UTC";
    private static final String USUARIO = "root";
    private static final String CLAVE   = "";
    private static final String DRIVER  = "com.mysql.cj.jdbc.Driver";

    private static ConexionBaseDatos instancia;
    private Connection conexion;

    private ConexionBaseDatos() {
        try {
            Class.forName(DRIVER);
            this.conexion = DriverManager.getConnection(URL, USUARIO, CLAVE);
        } catch (Exception e) {
            System.err.println("[Femy-BD] " + e.getMessage());
        }
    }

    public static ConexionBaseDatos obtenerInstancia() {
        if (instancia == null) instancia = new ConexionBaseDatos();
        return instancia;
    }

    public Connection obtenerConexion() {
        try {
            if (conexion == null || conexion.isClosed())
                conexion = DriverManager.getConnection(URL, USUARIO, CLAVE);
        } catch (SQLException e) {
            System.err.println("[Femy-BD] Reconexión: " + e.getMessage());
        }
        return conexion;
    }
}
