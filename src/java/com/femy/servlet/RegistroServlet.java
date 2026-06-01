package com.femy.servlet;

import com.femy.dao.CuentaDAO;
import com.femy.dao.UsuariaDAO;
import com.femy.dao.RecordatorioDAO;
import com.femy.modelo.*;
import com.femy.util.Validaciones;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;

/**
 * RegistroServlet — Módulo de creación de cuenta.
 * GET  /registro → muestra formulario JSP
 * POST /registro → valida y persiste cuenta + usuaria en MySQL
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
@WebServlet("/registro")
public class RegistroServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CuentaDAO      cuentaDAO;
    private UsuariaDAO     usuariaDAO;
    private RecordatorioDAO recordatorioDAO;

    @Override
    public void init() throws ServletException {
        cuentaDAO       = new CuentaDAO();
        usuariaDAO      = new UsuariaDAO();
        recordatorioDAO = new RecordatorioDAO();
    }

    /** GET → Muestra formulario de registro */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.getRequestDispatcher("/vistas/registro.jsp").forward(req, res);
    }

    /** POST → Procesa y guarda el registro en la BD */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        // Leer todos los parámetros del formulario
        String correo       = req.getParameter("correo");
        String contrasena   = req.getParameter("contrasena");
        String confirmacion = req.getParameter("confirmacion");
        String nombre       = req.getParameter("nombre");
        String apellido     = req.getParameter("apellido");
        String fechaTxt     = req.getParameter("fechaNacimiento");
        String sexoTxt      = req.getParameter("sexo");

        // Validaciones en cascada
        String error = validar(correo, contrasena, confirmacion, nombre, apellido);
        if (error != null) {
            req.setAttribute("mensajeError", error);
            repoblar(req, correo, nombre, apellido, fechaTxt, sexoTxt);
            req.getRequestDispatcher("/vistas/registro.jsp").forward(req, res);
            return;
        }

        // Parsear fecha
        LocalDate fechaNacimiento = null;
        if (fechaTxt != null && !fechaTxt.trim().isEmpty()) {
            try { fechaNacimiento = LocalDate.parse(fechaTxt.trim()); }
            catch (DateTimeParseException e) {
                req.setAttribute("mensajeError", "Formato de fecha inválido.");
                repoblar(req, correo, nombre, apellido, fechaTxt, sexoTxt);
                req.getRequestDispatcher("/vistas/registro.jsp").forward(req, res);
                return;
            }
        }

        // Verificar correo duplicado
        if (cuentaDAO.existeCorreo(correo.trim().toLowerCase())) {
            req.setAttribute("mensajeError", "Ya existe una cuenta con ese correo electrónico.");
            repoblar(req, correo, nombre, apellido, fechaTxt, sexoTxt);
            req.getRequestDispatcher("/vistas/registro.jsp").forward(req, res);
            return;
        }

        // === PERSISTENCIA JDBC ===

        // 1. Insertar cuenta
        Cuenta nuevaCuenta = new Cuenta(correo.trim().toLowerCase(), contrasena);
        int idCuenta = cuentaDAO.insertar(nuevaCuenta);
        if (idCuenta == -1) {
            req.setAttribute("mensajeError", "Error al crear la cuenta. Intenta de nuevo.");
            req.getRequestDispatcher("/vistas/registro.jsp").forward(req, res);
            return;
        }

        // 2. Insertar usuaria
        char sexo = (sexoTxt != null && !sexoTxt.isEmpty()) ? sexoTxt.charAt(0) : 'F';
        Usuaria nuevaUsuaria = new Usuaria(idCuenta, nombre.trim(),
                apellido.trim(), fechaNacimiento, sexo);
        int idUsuaria = usuariaDAO.insertar(nuevaUsuaria);
        if (idUsuaria == -1) {
            cuentaDAO.eliminar(idCuenta); // rollback manual
            req.setAttribute("mensajeError", "Error al guardar datos personales.");
            req.getRequestDispatcher("/vistas/registro.jsp").forward(req, res);
            return;
        }

        // 3. Crear recordatorios por defecto
        recordatorioDAO.insertar(new Recordatorio(idUsuaria, "INICIO_PERIODO", true));
        recordatorioDAO.insertar(new Recordatorio(idUsuaria, "FIN_PERIODO",    true));
        recordatorioDAO.insertar(new Recordatorio(idUsuaria, "OVULACION",      false));

        // 4. Redirigir al login con mensaje de éxito
        req.getSession(true).setAttribute("mensajeRegistro",
            "¡Cuenta creada exitosamente! Bienvenida a Femy, " + nombre + ". Ya puedes iniciar sesión.");
        res.sendRedirect(req.getContextPath() + "/bienvenida");
    }

    /** Valida todos los campos y retorna el primer error encontrado */
    private String validar(String correo, String contrasena, String confirmacion,
                            String nombre, String apellido) {
        if (!Validaciones.esCorreoValido(correo))
            return "El formato del correo electrónico no es válido.";
        if (!Validaciones.esContrasenaValida(contrasena))
            return Validaciones.mensajeErrorContrasena(contrasena);
        if (!Validaciones.contrasenasCoinciden(contrasena, confirmacion))
            return "Las contraseñas no coinciden.";
        if (!Validaciones.esNombreValido(nombre))
            return "El nombre debe tener entre 2 y 50 caracteres.";
        if (!Validaciones.esNombreValido(apellido))
            return "El apellido debe tener entre 2 y 50 caracteres.";
        return null;
    }

    /** Repobla los campos del formulario tras un error */
    private void repoblar(HttpServletRequest req, String correo, String nombre,
                          String apellido, String fecha, String sexo) {
        req.setAttribute("correoIngresado",   correo);
        req.setAttribute("nombreIngresado",   nombre);
        req.setAttribute("apellidoIngresado", apellido);
        req.setAttribute("fechaIngresada",    fecha);
        req.setAttribute("sexoIngresado",     sexo);
    }
}
