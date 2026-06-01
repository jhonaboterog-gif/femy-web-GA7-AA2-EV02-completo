package com.femy.dao;

import com.femy.modelo.Cuenta;
import com.femy.util.ConexionBaseDatos;
import java.sql.*;
import java.util.*;

/**
 * CuentaDAO — CRUD para tabla `cuenta`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
public class CuentaDAO {
    private final Connection cx;

    private static final String SQL_INSERTAR        = "INSERT INTO cuenta (CorreoElectronico, Contrasena, Estado) VALUES (?,?,?)";
    private static final String SQL_POR_ID          = "SELECT * FROM cuenta WHERE IDCuenta=?";
    private static final String SQL_POR_CORREO      = "SELECT * FROM cuenta WHERE CorreoElectronico=?";
    private static final String SQL_TODAS           = "SELECT * FROM cuenta ORDER BY IDCuenta DESC";
    private static final String SQL_ACTUALIZAR      = "UPDATE cuenta SET CorreoElectronico=?,Contrasena=?,Estado=? WHERE IDCuenta=?";
    private static final String SQL_UPD_CONTRASENA  = "UPDATE cuenta SET Contrasena=? WHERE IDCuenta=?";
    private static final String SQL_ELIMINAR        = "DELETE FROM cuenta WHERE IDCuenta=?";
    private static final String SQL_EXISTE          = "SELECT COUNT(*) FROM cuenta WHERE CorreoElectronico=?";
    private static final String SQL_AUTENTICAR      = "SELECT * FROM cuenta WHERE CorreoElectronico=? AND Contrasena=? AND Estado='ACTIVA'";

    public CuentaDAO() { cx = ConexionBaseDatos.obtenerInstancia().obtenerConexion(); }

    public int insertar(Cuenta c) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_INSERTAR, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, c.getCorreoElectronico());
            ps.setString(2, c.getContrasena());
            ps.setString(3, c.getEstado() != null ? c.getEstado() : "ACTIVA");
            if (ps.executeUpdate() > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) { System.err.println("[CuentaDAO] insertar: " + e.getMessage()); }
        return -1;
    }

    public Cuenta consultarPorId(int id) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_POR_ID)) {
            ps.setInt(1, id); ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) { System.err.println("[CuentaDAO] porId: " + e.getMessage()); }
        return null;
    }

    public Cuenta consultarPorCorreo(String correo) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_POR_CORREO)) {
            ps.setString(1, correo); ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) { System.err.println("[CuentaDAO] porCorreo: " + e.getMessage()); }
        return null;
    }

    public List<Cuenta> consultarTodas() {
        List<Cuenta> lista = new ArrayList<>();
        try (PreparedStatement ps = cx.prepareStatement(SQL_TODAS)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) lista.add(mapear(rs));
        } catch (SQLException e) { System.err.println("[CuentaDAO] todas: " + e.getMessage()); }
        return lista;
    }

    public boolean existeCorreo(String correo) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_EXISTE)) {
            ps.setString(1, correo); ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1) > 0;
        } catch (SQLException e) { System.err.println("[CuentaDAO] existe: " + e.getMessage()); }
        return false;
    }

    public Cuenta autenticar(String correo, String contrasena) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_AUTENTICAR)) {
            ps.setString(1, correo); ps.setString(2, contrasena);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) { System.err.println("[CuentaDAO] autenticar: " + e.getMessage()); }
        return null;
    }

    public boolean actualizar(Cuenta c) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_ACTUALIZAR)) {
            ps.setString(1, c.getCorreoElectronico());
            ps.setString(2, c.getContrasena());
            ps.setString(3, c.getEstado());
            ps.setInt(4, c.getIdCuenta());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[CuentaDAO] actualizar: " + e.getMessage()); }
        return false;
    }

    public boolean actualizarContrasena(int idCuenta, String nueva) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_UPD_CONTRASENA)) {
            ps.setString(1, nueva); ps.setInt(2, idCuenta);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[CuentaDAO] updContrasena: " + e.getMessage()); }
        return false;
    }

    public boolean eliminar(int idCuenta) {
        try (PreparedStatement ps = cx.prepareStatement(SQL_ELIMINAR)) {
            ps.setInt(1, idCuenta); return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[CuentaDAO] eliminar: " + e.getMessage()); }
        return false;
    }

    private Cuenta mapear(ResultSet rs) throws SQLException {
        return new Cuenta(rs.getInt("IDCuenta"), rs.getString("CorreoElectronico"),
                          rs.getString("Contrasena"), rs.getString("Estado"));
    }
}
