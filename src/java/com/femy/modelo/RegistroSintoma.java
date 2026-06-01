package com.femy.modelo;
import java.time.LocalDate;

/**
 * RegistroSintoma — Relación usuaria-síntoma por día.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
public class RegistroSintoma {
    private int       idRegistro;
    private int       idUsuaria;
    private int       idSintoma;
    private LocalDate fecha;
    private int       intensidad; // 1=Leve 2=Moderado 3=Intenso
    private String    nombreSintoma;
    private String    iconoSintoma;

    public RegistroSintoma() {}
    public RegistroSintoma(int idUsuaria, int idSintoma, LocalDate fecha, int intensidad) {
        this.idUsuaria = idUsuaria; this.idSintoma = idSintoma;
        this.fecha = fecha; this.intensidad = intensidad;
    }

    public int       getIdRegistro()              { return idRegistro; }
    public void      setIdRegistro(int v)         { idRegistro = v; }
    public int       getIdUsuaria()               { return idUsuaria; }
    public void      setIdUsuaria(int v)          { idUsuaria = v; }
    public int       getIdSintoma()               { return idSintoma; }
    public void      setIdSintoma(int v)          { idSintoma = v; }
    public LocalDate getFecha()                   { return fecha; }
    public void      setFecha(LocalDate v)        { fecha = v; }
    public int       getIntensidad()              { return intensidad; }
    public void      setIntensidad(int v)         { intensidad = v; }
    public String    getNombreSintoma()           { return nombreSintoma; }
    public void      setNombreSintoma(String v)   { nombreSintoma = v; }
    public String    getIconoSintoma()            { return iconoSintoma; }
    public void      setIconoSintoma(String v)    { iconoSintoma = v; }

    public String obtenerEtiquetaIntensidad() {
        return switch (intensidad) {
            case 1 -> "Leve";
            case 2 -> "Moderado";
            case 3 -> "Intenso";
            default -> "Sin datos";
        };
    }
}
