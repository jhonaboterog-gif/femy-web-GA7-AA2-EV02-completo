package com.femy.dao;

import com.femy.modelo.CicloMenstrual;
import com.femy.util.ConexionBaseDatos;
import java.sql.*;
import java.util.*;

/**
 * CicloMenstrualDAO — CRUD para tabla `ciclo_menstrual`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
public class CicloMenstrualDAO {
    private final Connection cx;

    public CicloMenstrualDAO() { cx = ConexionBaseDatos.obtenerInstancia().obtenerConexion(); }

    /** Inserta un nuevo ciclo y retorna el ID generado */
    public int insertar(CicloMenstrual c) {
        String sql = "INSERT INTO ciclo_menstrual (IDUsuaria,FechaInicio,FechaFin,DuracionCiclo,DuracionPeriodo,Notas) VALUES(?,?,?,?,?,?)";
        try (PreparedStatement ps = cx.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, c.getIdUsuaria());
            ps.setDate(2, Date.valueOf(c.getFechaInicio()));
            ps.setDate(3, c.getFechaFin() != null ? Date.valueOf(c.getFechaFin()) : null);
            ps.setInt(4, c.getDuracionCiclo());
            ps.setInt(5, c.getDuracionPeriodo());
            ps.setString(6, c.getNotas());
            if (ps.executeUpdate() > 0) { ResultSet r = ps.getGeneratedKeys(); if (r.next()) return r.getInt(1); }
        } catch (SQLException e) { System.err.println("[CicloDAO] insertar: " + e.getMessage()); }
        return -1;
    }

    /** Consulta el ciclo más reciente de una usuaria */
    public CicloMenstrual consultarUltimoCiclo(int idUsuaria) {
        String sql = "SELECT * FROM ciclo_menstrual WHERE IDUsuaria=? ORDER BY FechaInicio DESC LIMIT 1";
        try (PreparedStatement ps = cx.prepareStatement(sql)) {
            ps.setInt(1, idUsuaria); ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) { System.err.println("[CicloDAO] ultimoCiclo: " + e.getMessage()); }
        return null;
    }

    /** Consulta todos los ciclos de una usuaria ordenados por fecha */
    public List<CicloMenstrual> consultarPorUsuaria(int idUsuaria) {
        List<CicloMenstrual> lista = new ArrayList<>();
        String sql = "SELECT * FROM ciclo_menstrual WHERE IDUsuaria=? ORDER BY FechaInicio DESC";
        try (PreparedStatement ps = cx.prepareStatement(sql)) {
            ps.setInt(1, idUsuaria); ResultSet rs = ps.executeQuery();
            while (rs.next()) lista.add(mapear(rs));
        } catch (SQLException e) { System.err.println("[CicloDAO] porUsuaria: " + e.getMessage()); }
        return lista;
    }

    /** Actualiza los datos de un ciclo */
    public boolean actualizar(CicloMenstrual c) {
        String sql = "UPDATE ciclo_menstrual SET FechaFin=?,DuracionCiclo=?,DuracionPeriodo=?,Notas=? WHERE IDCiclo=?";
        try (PreparedStatement ps = cx.prepareStatement(sql)) {
            ps.setDate(1, c.getFechaFin() != null ? Date.valueOf(c.getFechaFin()) : null);
            ps.setInt(2, c.getDuracionCiclo()); ps.setInt(3, c.getDuracionPeriodo());
            ps.setString(4, c.getNotas()); ps.setInt(5, c.getIdCiclo());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[CicloDAO] actualizar: " + e.getMessage()); }
        return false;
    }

    /** Elimina un ciclo por ID */
    public boolean eliminar(int idCiclo) {
        try (PreparedStatement ps = cx.prepareStatement("DELETE FROM ciclo_menstrual WHERE IDCiclo=?")) {
            ps.setInt(1, idCiclo); return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[CicloDAO] eliminar: " + e.getMessage()); }
        return false;
    }

    /** Cuenta el total de ciclos de una usuaria */
    public int contarCiclos(int idUsuaria) {
        try (PreparedStatement ps = cx.prepareStatement(
                "SELECT COUNT(*) FROM ciclo_menstrual WHERE IDUsuaria=?")) {
            ps.setInt(1, idUsuaria); ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { System.err.println("[CicloDAO] contar: " + e.getMessage()); }
        return 0;
    }

    /** Calcula la duración promedio de los ciclos */
    public double calcularPromedioDuracion(int idUsuaria) {
        try (PreparedStatement ps = cx.prepareStatement(
                "SELECT AVG(DuracionCiclo) FROM ciclo_menstrual WHERE IDUsuaria=?")) {
            ps.setInt(1, idUsuaria); ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) { System.err.println("[CicloDAO] promedio: " + e.getMessage()); }
        return 28.0;
    }

    private CicloMenstrual mapear(ResultSet rs) throws SQLException {
        CicloMenstrual c = new CicloMenstrual();
        c.setIdCiclo(rs.getInt("IDCiclo"));
        c.setIdUsuaria(rs.getInt("IDUsuaria"));
        Date fi = rs.getDate("FechaInicio"); if (fi != null) c.setFechaInicio(fi.toLocalDate());
        Date ff = rs.getDate("FechaFin");    if (ff != null) c.setFechaFin(ff.toLocalDate());
        c.setDuracionCiclo(rs.getInt("DuracionCiclo"));
        c.setDuracionPeriodo(rs.getInt("DuracionPeriodo"));
        c.setNotas(rs.getString("Notas"));
        return c;
    }
}
