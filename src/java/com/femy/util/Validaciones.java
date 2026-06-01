package com.femy.util;

/**
 * Validaciones — Métodos estáticos de validación para formularios web.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
public class Validaciones {

    private Validaciones() {}

    public static boolean esCorreoValido(String correo) {
        return correo != null && correo.matches("^[a-zA-Z0-9._%+\\-]+@[a-zA-Z0-9.\\-]+\\.[a-zA-Z]{2,}$");
    }

    public static boolean esContrasenaValida(String c) {
        return c != null && c.length() >= 8
            && c.chars().anyMatch(Character::isUpperCase)
            && c.chars().anyMatch(Character::isDigit);
    }

    public static boolean contrasenasCoinciden(String c1, String c2) {
        return c1 != null && c1.equals(c2);
    }

    public static boolean esNombreValido(String n) {
        return n != null && n.trim().length() >= 2 && n.trim().length() <= 50;
    }

    public static boolean noEstaVacio(String t) {
        return t != null && !t.trim().isEmpty();
    }

    public static String mensajeErrorContrasena(String c) {
        if (c == null || c.isEmpty())                              return "La contraseña es obligatoria.";
        if (c.length() < 8)                                        return "Mínimo 8 caracteres.";
        if (!c.chars().anyMatch(Character::isUpperCase))           return "Debe tener una mayúscula.";
        if (!c.chars().anyMatch(Character::isDigit))               return "Debe tener un número.";
        return "";
    }

    public static String escaparHtml(String t) {
        if (t == null) return "";
        return t.replace("&","&amp;").replace("<","&lt;")
                .replace(">","&gt;").replace("\"","&quot;").replace("'","&#x27;");
    }
}
