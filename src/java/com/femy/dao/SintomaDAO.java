package com.femy.dao;

import com.femy.modelo.*;
import com.femy.util.ConexionBaseDatos;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

/**
 * SintomaDAO — Consulta del catálogo de síntomas.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
public class SintomaDAO {
    private final Connection cx;
    public SintomaDAO() { cx = ConexionBaseDatos.obtenerInstancia().obtenerConexion(); }

    public List<Sintoma> consultarTodos() {
        List<Sintoma> lista = new ArrayList<>();
        try (PreparedStatement ps = cx.prepareStatement("SELECT * FROM sintoma ORDER BY Categoria,Nombre")) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) lista.add(new Sintoma(rs.getInt("IDSintoma"),
                    rs.getString("Nombre"), rs.getString("Categoria"), rs.getString("Icono")));
        } catch (SQLException e) { System.err.println("[SintomaDAO] todos: " + e.getMessage()); }
        return lista;
    }

    public Sintoma consultarPorId(int id) {
        try (PreparedStatement ps = cx.prepareStatement("SELECT * FROM sintoma WHERE IDSintoma=?")) {
            ps.setInt(1, id); ResultSet rs = ps.executeQuery();
            if (rs.next()) return new Sintoma(rs.getInt("IDSintoma"),
                    rs.getString("Nombre"), rs.getString("Categoria"), rs.getString("Icono"));
        } catch (SQLException e) { System.err.println("[SintomaDAO] porId: " + e.getMessage()); }
        return null;
    }
}
