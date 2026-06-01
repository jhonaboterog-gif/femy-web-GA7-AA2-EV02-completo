package com.femy.servlet;

import com.femy.dao.*;
import com.femy.modelo.*;
import com.femy.util.Validaciones;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;

/**
 * BienvenidaServlet — Módulo de inicio de sesión.
 * GET  /bienvenida → muestra formulario JSP
 * POST /bienvenida → autentica y crea sesión HTTP
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
@WebServlet("/bienvenida")
public class BienvenidaServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CuentaDAO  cuentaDAO;
    private UsuariaDAO usuariaDAO;

    @Override
    public void init() throws ServletException {
        cuentaDAO  = new CuentaDAO();
        usuariaDAO = new UsuariaDAO();
    }

    /** GET → Muestra el formulario de login */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession sesion = req.getSession(false);
        if (sesion != null && sesion.getAttribute("usuariaActiva") != null) {
            res.sendRedirect(req.getContextPath() + "/inicio");
            return;
        }
        req.getRequestDispatcher("/vistas/bienvenida.jsp").forward(req, res);
    }

    /** POST → Procesa credenciales */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String correo     = req.getParameter("correo");
        String contrasena = req.getParameter("contrasena");

        // Validaciones básicas
        if (!Validaciones.noEstaVacio(correo) || !Validaciones.noEstaVacio(contrasena)) {
            req.setAttribute("mensajeError", "Todos los campos son obligatorios.");
            req.setAttribute("correoIngresado", correo);
            req.getRequestDispatcher("/vistas/bienvenida.jsp").forward(req, res);
            return;
        }

        if (!Validaciones.esCorreoValido(correo)) {
            req.setAttribute("mensajeError", "El formato del correo no es válido.");
            req.setAttribute("correoIngresado", correo);
            req.getRequestDispatcher("/vistas/bienvenida.jsp").forward(req, res);
            return;
        }

        // Autenticar con JDBC
        Cuenta cuenta = cuentaDAO.autenticar(correo.trim().toLowerCase(), contrasena);

        if (cuenta != null) {
            Usuaria usuaria = usuariaDAO.consultarPorCuenta(cuenta.getIdCuenta());
            HttpSession sesion = req.getSession(true);
            sesion.setAttribute("cuentaActiva",  cuenta);
            sesion.setAttribute("usuariaActiva", usuaria);
            sesion.setAttribute("mensajeExito",
                "¡Bienvenida de nuevo, " + (usuaria != null ? usuaria.getNombre() : "") + "!");
            res.sendRedirect(req.getContextPath() + "/inicio");
        } else {
            req.setAttribute("mensajeError", "Correo electrónico o contraseña incorrectos.");
            req.setAttribute("correoIngresado", correo);
            req.getRequestDispatcher("/vistas/bienvenida.jsp").forward(req, res);
        }
    }
}
