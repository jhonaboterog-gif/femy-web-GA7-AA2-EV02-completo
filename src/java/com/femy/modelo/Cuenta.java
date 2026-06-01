package com.femy.modelo;

/**
 * Cuenta — Entidad tabla `cuenta`.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
public class Cuenta {
    private int    idCuenta;
    private String correoElectronico;
    private String contrasena;
    private String estado;

    public Cuenta() {}
    public Cuenta(String correo, String contrasena) {
        this.correoElectronico = correo;
        this.contrasena = contrasena;
        this.estado = "ACTIVA";
    }
    public Cuenta(int id, String correo, String contrasena, String estado) {
        this.idCuenta = id; this.correoElectronico = correo;
        this.contrasena = contrasena; this.estado = estado;
    }

    public int    getIdCuenta()                  { return idCuenta; }
    public void   setIdCuenta(int v)             { idCuenta = v; }
    public String getCorreoElectronico()         { return correoElectronico; }
    public void   setCorreoElectronico(String v) { correoElectronico = v; }
    public String getContrasena()                { return contrasena; }
    public void   setContrasena(String v)        { contrasena = v; }
    public String getEstado()                    { return estado; }
    public void   setEstado(String v)            { estado = v; }
}
