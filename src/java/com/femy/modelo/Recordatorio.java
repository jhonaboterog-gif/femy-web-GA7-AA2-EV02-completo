package com.femy.modelo;

/**
 * Recordatorio — Entidad tabla `recordatorio`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
public class Recordatorio {
    private int     idRecordatorio;
    private int     idUsuaria;
    private String  tipo;
    private boolean activo;
    private String  horaNotificacion;

    public Recordatorio() {}
    public Recordatorio(int idUsuaria, String tipo, boolean activo) {
        this.idUsuaria = idUsuaria; this.tipo = tipo; this.activo = activo;
        this.horaNotificacion = "08:00:00";
    }

    public int     getIdRecordatorio()              { return idRecordatorio; }
    public void    setIdRecordatorio(int v)         { idRecordatorio = v; }
    public int     getIdUsuaria()                   { return idUsuaria; }
    public void    setIdUsuaria(int v)              { idUsuaria = v; }
    public String  getTipo()                        { return tipo; }
    public void    setTipo(String v)                { tipo = v; }
    public boolean isActivo()                       { return activo; }
    public void    setActivo(boolean v)             { activo = v; }
    public String  getHoraNotificacion()            { return horaNotificacion; }
    public void    setHoraNotificacion(String v)    { horaNotificacion = v; }

    public String obtenerEtiqueta() {
        return switch (tipo) {
            case "INICIO_PERIODO" -> "Inicio del período";
            case "FIN_PERIODO"    -> "Fin del período";
            case "OVULACION"      -> "Ovulación";
            case "MEDICAMENTO"    -> "Medicamento";
            default               -> "Otro";
        };
    }
}
