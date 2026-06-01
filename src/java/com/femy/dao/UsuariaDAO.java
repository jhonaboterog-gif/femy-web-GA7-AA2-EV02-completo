package com.femy.dao;

import com.femy.modelo.Usuaria;
import com.femy.util.ConexionBaseDatos;
import java.sql.*;
import java.util.*;

/**
 * UsuariaDAO — CRUD para tabla `usuaria`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
public class UsuariaDAO {
    private final Connection cx;

    public UsuariaDAO() { cx = ConexionBaseDatos.obtenerInstancia().obtenerConexion(); }

    public int insertar(Usuaria u) {
        String sql = "INSERT INTO usuaria (IDCuenta,Nombre,Apellido,FechaNacimiento,Sexo) VALUES(?,?,?,?,?)";
        try (PreparedStatement ps = cx.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, u.getIdCuenta()); ps.setString(2, u.getNombre());
            ps.setString(3, u.getApellido());
            ps.setDate(4, u.getFechaNacimiento() != null ? Date.valueOf(u.getFechaNacimiento()) : null);
            ps.setString(5, String.valueOf(u.getSexo()));
            if (ps.executeUpdate() > 0) { ResultSet r = ps.getGeneratedKeys(); if (r.next()) return r.getInt(1); }
        } catch (SQLException e) { System.err.println("[UsuariaDAO] insertar: " + e.getMessage()); }
        return -1;
    }

    public Usuaria consultarPorId(int id) {
        try (PreparedStatement ps = cx.prepareStatement("SELECT * FROM usuaria WHERE IDUsuaria=?")) {
            ps.setInt(1, id); ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) { System.err.println("[UsuariaDAO] porId: " + e.getMessage()); }
        return null;
    }

    public Usuaria consultarPorCuenta(int idCuenta) {
        try (PreparedStatement ps = cx.prepareStatement("SELECT * FROM usuaria WHERE IDCuenta=?")) {
            ps.setInt(1, idCuenta); ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) { System.err.println("[UsuariaDAO] porCuenta: " + e.getMessage()); }
        return null;
    }

    public boolean actualizar(Usuaria u) {
        String sql = "UPDATE usuaria SET Nombre=?,Apellido=?,FechaNacimiento=?,Sexo=? WHERE IDUsuaria=?";
        try (PreparedStatement ps = cx.prepareStatement(sql)) {
            ps.setString(1, u.getNombre()); ps.setString(2, u.getApellido());
            ps.setDate(3, u.getFechaNacimiento() != null ? Date.valueOf(u.getFechaNacimiento()) : null);
            ps.setString(4, String.valueOf(u.getSexo())); ps.setInt(5, u.getIdUsuaria());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[UsuariaDAO] actualizar: " + e.getMessage()); }
        return false;
    }

    public boolean eliminar(int id) {
        try (PreparedStatement ps = cx.prepareStatement("DELETE FROM usuaria WHERE IDUsuaria=?")) {
            ps.setInt(1, id); return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[UsuariaDAO] eliminar: " + e.getMessage()); }
        return false;
    }

    private Usuaria mapear(ResultSet rs) throws SQLException {
        Usuaria u = new Usuaria();
        u.setIdUsuaria(rs.getInt("IDUsuaria")); u.setIdCuenta(rs.getInt("IDCuenta"));
        u.setNombre(rs.getString("Nombre")); u.setApellido(rs.getString("Apellido"));
        Date f = rs.getDate("FechaNacimiento"); if (f != null) u.setFechaNacimiento(f.toLocalDate());
        String s = rs.getString("Sexo"); if (s != null && !s.isEmpty()) u.setSexo(s.charAt(0));
        return u;
    }
}
