package com.femy.dao;

import com.femy.modelo.Recordatorio;
import com.femy.util.ConexionBaseDatos;
import java.sql.*;
import java.util.*;

/**
 * RecordatorioDAO — CRUD para tabla `recordatorio`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
public class RecordatorioDAO {
    private final Connection cx;
    public RecordatorioDAO() { cx = ConexionBaseDatos.obtenerInstancia().obtenerConexion(); }

    public int insertar(Recordatorio r) {
        String sql = "INSERT INTO recordatorio (IDUsuaria,Tipo,Activo,HoraNotificacion) VALUES(?,?,?,?)";
        try (PreparedStatement ps = cx.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, r.getIdUsuaria()); ps.setString(2, r.getTipo());
            ps.setBoolean(3, r.isActivo());
            ps.setString(4, r.getHoraNotificacion() != null ? r.getHoraNotificacion() : "08:00:00");
            if (ps.executeUpdate() > 0) { ResultSet rs = ps.getGeneratedKeys(); if (rs.next()) return rs.getInt(1); }
        } catch (SQLException e) { System.err.println("[RecordatorioDAO] insertar: " + e.getMessage()); }
        return -1;
    }

    public List<Recordatorio> consultarPorUsuaria(int idUsuaria) {
        List<Recordatorio> lista = new ArrayList<>();
        try (PreparedStatement ps = cx.prepareStatement(
                "SELECT * FROM recordatorio WHERE IDUsuaria=? ORDER BY Tipo")) {
            ps.setInt(1, idUsuaria); ResultSet rs = ps.executeQuery();
            while (rs.next()) lista.add(mapear(rs));
        } catch (SQLException e) { System.err.println("[RecordatorioDAO] porUsuaria: " + e.getMessage()); }
        return lista;
    }

    public boolean actualizarEstado(int idRecordatorio, boolean activo) {
        try (PreparedStatement ps = cx.prepareStatement(
                "UPDATE recordatorio SET Activo=? WHERE IDRecordatorio=?")) {
            ps.setBoolean(1, activo); ps.setInt(2, idRecordatorio);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[RecordatorioDAO] updEstado: " + e.getMessage()); }
        return false;
    }

    public boolean actualizar(Recordatorio r) {
        try (PreparedStatement ps = cx.prepareStatement(
                "UPDATE recordatorio SET Tipo=?,Activo=?,HoraNotificacion=? WHERE IDRecordatorio=?")) {
            ps.setString(1, r.getTipo()); ps.setBoolean(2, r.isActivo());
            ps.setString(3, r.getHoraNotificacion()); ps.setInt(4, r.getIdRecordatorio());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[RecordatorioDAO] actualizar: " + e.getMessage()); }
        return false;
    }

    public boolean eliminar(int id) {
        try (PreparedStatement ps = cx.prepareStatement("DELETE FROM recordatorio WHERE IDRecordatorio=?")) {
            ps.setInt(1, id); return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[RecordatorioDAO] eliminar: " + e.getMessage()); }
        return false;
    }

    private Recordatorio mapear(ResultSet rs) throws SQLException {
        Recordatorio r = new Recordatorio();
        r.setIdRecordatorio(rs.getInt("IDRecordatorio"));
        r.setIdUsuaria(rs.getInt("IDUsuaria")); r.setTipo(rs.getString("Tipo"));
        r.setActivo(rs.getBoolean("Activo")); r.setHoraNotificacion(rs.getString("HoraNotificacion"));
        return r;
    }
}
