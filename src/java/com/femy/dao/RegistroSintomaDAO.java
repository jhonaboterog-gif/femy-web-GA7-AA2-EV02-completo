package com.femy.dao;

import com.femy.modelo.RegistroSintoma;
import com.femy.util.ConexionBaseDatos;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

/**
 * RegistroSintomaDAO — CRUD para tabla `registro_sintoma`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
public class RegistroSintomaDAO {
    private final Connection cx;
    public RegistroSintomaDAO() { cx = ConexionBaseDatos.obtenerInstancia().obtenerConexion(); }

    public int insertar(RegistroSintoma r) {
        String sql = "INSERT INTO registro_sintoma (IDUsuaria,IDSintoma,Fecha,Intensidad) VALUES(?,?,?,?)";
        try (PreparedStatement ps = cx.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, r.getIdUsuaria()); ps.setInt(2, r.getIdSintoma());
            ps.setDate(3, Date.valueOf(r.getFecha())); ps.setInt(4, r.getIntensidad());
            if (ps.executeUpdate() > 0) { ResultSet rs = ps.getGeneratedKeys(); if (rs.next()) return rs.getInt(1); }
        } catch (SQLException e) { System.err.println("[RegSintDAO] insertar: " + e.getMessage()); }
        return -1;
    }

    /** Consulta síntomas de una usuaria en una fecha específica */
    public List<RegistroSintoma> consultarPorFecha(int idUsuaria, LocalDate fecha) {
        List<RegistroSintoma> lista = new ArrayList<>();
        String sql = "SELECT rs.*, s.Nombre AS NombreSintoma, s.Icono FROM registro_sintoma rs " +
                     "JOIN sintoma s ON rs.IDSintoma = s.IDSintoma " +
                     "WHERE rs.IDUsuaria=? AND rs.Fecha=?";
        try (PreparedStatement ps = cx.prepareStatement(sql)) {
            ps.setInt(1, idUsuaria); ps.setDate(2, Date.valueOf(fecha));
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                RegistroSintoma reg = mapear(rs);
                reg.setNombreSintoma(rs.getString("NombreSintoma"));
                reg.setIconoSintoma(rs.getString("Icono"));
                lista.add(reg);
            }
        } catch (SQLException e) { System.err.println("[RegSintDAO] porFecha: " + e.getMessage()); }
        return lista;
    }

    /** Consulta todos los síntomas de una usuaria en un rango de fechas */
    public List<RegistroSintoma> consultarPorRango(int idUsuaria, LocalDate desde, LocalDate hasta) {
        List<RegistroSintoma> lista = new ArrayList<>();
        String sql = "SELECT rs.*, s.Nombre AS NombreSintoma, s.Icono FROM registro_sintoma rs " +
                     "JOIN sintoma s ON rs.IDSintoma = s.IDSintoma " +
                     "WHERE rs.IDUsuaria=? AND rs.Fecha BETWEEN ? AND ? ORDER BY rs.Fecha DESC";
        try (PreparedStatement ps = cx.prepareStatement(sql)) {
            ps.setInt(1, idUsuaria); ps.setDate(2, Date.valueOf(desde)); ps.setDate(3, Date.valueOf(hasta));
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                RegistroSintoma reg = mapear(rs);
                reg.setNombreSintoma(rs.getString("NombreSintoma"));
                reg.setIconoSintoma(rs.getString("Icono"));
                lista.add(reg);
            }
        } catch (SQLException e) { System.err.println("[RegSintDAO] porRango: " + e.getMessage()); }
        return lista;
    }

    /** Cuenta ocurrencias de cada síntoma para análisis */
    public Map<String,Integer> contarFrecuencias(int idUsuaria) {
        Map<String,Integer> mapa = new LinkedHashMap<>();
        String sql = "SELECT s.Nombre, COUNT(*) AS total FROM registro_sintoma rs " +
                     "JOIN sintoma s ON rs.IDSintoma=s.IDSintoma " +
                     "WHERE rs.IDUsuaria=? GROUP BY s.Nombre ORDER BY total DESC";
        try (PreparedStatement ps = cx.prepareStatement(sql)) {
            ps.setInt(1, idUsuaria); ResultSet rs = ps.executeQuery();
            while (rs.next()) mapa.put(rs.getString("Nombre"), rs.getInt("total"));
        } catch (SQLException e) { System.err.println("[RegSintDAO] frecuencias: " + e.getMessage()); }
        return mapa;
    }

    public boolean eliminar(int idRegistro) {
        try (PreparedStatement ps = cx.prepareStatement("DELETE FROM registro_sintoma WHERE IDRegistro=?")) {
            ps.setInt(1, idRegistro); return ps.executeUpdate() > 0;
        } catch (SQLException e) { System.err.println("[RegSintDAO] eliminar: " + e.getMessage()); }
        return false;
    }

    private RegistroSintoma mapear(ResultSet rs) throws SQLException {
        RegistroSintoma r = new RegistroSintoma();
        r.setIdRegistro(rs.getInt("IDRegistro")); r.setIdUsuaria(rs.getInt("IDUsuaria"));
        r.setIdSintoma(rs.getInt("IDSintoma")); r.setIntensidad(rs.getInt("Intensidad"));
        Date f = rs.getDate("Fecha"); if (f != null) r.setFecha(f.toLocalDate());
        return r;
    }
}
