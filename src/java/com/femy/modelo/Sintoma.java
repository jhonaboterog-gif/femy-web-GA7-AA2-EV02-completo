package com.femy.modelo;
import java.time.LocalDate;

/**
 * Sintoma — Catálogo de síntomas disponibles.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
public class Sintoma {
    private int    idSintoma;
    private String nombre;
    private String categoria;
    private String icono;

    public Sintoma() {}
    public Sintoma(int id, String nombre, String categoria, String icono) {
        this.idSintoma = id; this.nombre = nombre;
        this.categoria = categoria; this.icono = icono;
    }

    public int    getIdSintoma()            { return idSintoma; }
    public void   setIdSintoma(int v)       { idSintoma = v; }
    public String getNombre()               { return nombre; }
    public void   setNombre(String v)       { nombre = v; }
    public String getCategoria()            { return categoria; }
    public void   setCategoria(String v)    { categoria = v; }
    public String getIcono()               { return icono; }
    public void   setIcono(String v)        { icono = v; }
}
