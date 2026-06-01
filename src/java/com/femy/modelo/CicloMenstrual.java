package com.femy.modelo;
import java.time.LocalDate;

/**
 * CicloMenstrual — Entidad tabla `ciclo_menstrual`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
public class CicloMenstrual {
    private int       idCiclo;
    private int       idUsuaria;
    private LocalDate fechaInicio;
    private LocalDate fechaFin;
    private int       duracionCiclo;
    private int       duracionPeriodo;
    private String    notas;

    public CicloMenstrual() {}
    public CicloMenstrual(int idUsuaria, LocalDate fechaInicio, int duracionCiclo, int duracionPeriodo) {
        this.idUsuaria = idUsuaria; this.fechaInicio = fechaInicio;
        this.duracionCiclo = duracionCiclo; this.duracionPeriodo = duracionPeriodo;
    }

    public int       getIdCiclo()                    { return idCiclo; }
    public void      setIdCiclo(int v)               { idCiclo = v; }
    public int       getIdUsuaria()                  { return idUsuaria; }
    public void      setIdUsuaria(int v)             { idUsuaria = v; }
    public LocalDate getFechaInicio()                { return fechaInicio; }
    public void      setFechaInicio(LocalDate v)     { fechaInicio = v; }
    public LocalDate getFechaFin()                   { return fechaFin; }
    public void      setFechaFin(LocalDate v)        { fechaFin = v; }
    public int       getDuracionCiclo()              { return duracionCiclo; }
    public void      setDuracionCiclo(int v)         { duracionCiclo = v; }
    public int       getDuracionPeriodo()            { return duracionPeriodo; }
    public void      setDuracionPeriodo(int v)       { duracionPeriodo = v; }
    public String    getNotas()                      { return notas; }
    public void      setNotas(String v)              { notas = v; }

    /** Calcula días para el próximo período */
    public long getDiasParaProximoPeriodo() {
        if (fechaInicio == null) return 0;
        LocalDate proximo = fechaInicio.plusDays(duracionCiclo);
        return java.time.temporal.ChronoUnit.DAYS.between(LocalDate.now(), proximo);
    }

    /** Retorna el día del ciclo actual */
    public long getDiaDelCiclo() {
        if (fechaInicio == null) return 1;
        long dias = java.time.temporal.ChronoUnit.DAYS.between(fechaInicio, LocalDate.now());
        return (dias % duracionCiclo) + 1;
    }

    /** Retorna el nombre de la fase actual */
    public String getFaseActual() {
        long dia = getDiaDelCiclo();
        if (dia <= duracionPeriodo)                               return "Período";
        if (dia <= duracionPeriodo + 5)                           return "Folicular";
        if (dia <= (duracionCiclo / 2) + 1)                      return "Fértil";
        if (dia == (duracionCiclo / 2) + 2)                      return "Ovulación";
        if (dia <= duracionCiclo - 4)                             return "Lútea";
        return "Premenstrual";
    }
}
