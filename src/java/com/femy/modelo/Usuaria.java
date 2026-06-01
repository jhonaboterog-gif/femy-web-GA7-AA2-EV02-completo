package com.femy.modelo;
import java.time.LocalDate;

/**
 * Usuaria — Entidad tabla `usuaria`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
public class Usuaria {
    private int       idUsuaria;
    private int       idCuenta;
    private String    nombre;
    private String    apellido;
    private LocalDate fechaNacimiento;
    private char      sexo;

    public Usuaria() {}
    public Usuaria(int idCuenta, String nombre, String apellido, LocalDate fecha, char sexo) {
        this.idCuenta = idCuenta; this.nombre = nombre; this.apellido = apellido;
        this.fechaNacimiento = fecha; this.sexo = sexo;
    }

    public int       getIdUsuaria()                  { return idUsuaria; }
    public void      setIdUsuaria(int v)             { idUsuaria = v; }
    public int       getIdCuenta()                   { return idCuenta; }
    public void      setIdCuenta(int v)              { idCuenta = v; }
    public String    getNombre()                     { return nombre; }
    public void      setNombre(String v)             { nombre = v; }
    public String    getApellido()                   { return apellido; }
    public void      setApellido(String v)           { apellido = v; }
    public LocalDate getFechaNacimiento()            { return fechaNacimiento; }
    public void      setFechaNacimiento(LocalDate v) { fechaNacimiento = v; }
    public char      getSexo()                       { return sexo; }
    public void      setSexo(char v)                 { sexo = v; }
    public String    obtenerNombreCompleto()         { return nombre + " " + apellido; }
}
