package com.femy.servlet;

import com.femy.dao.*;
import com.femy.modelo.*;
import com.femy.util.Validaciones;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.*;
import java.time.format.DateTimeParseException;
import java.util.*;

/**
 * InicioServlet — Dashboard principal.
 * GET /inicio → muestra resumen del ciclo, síntomas del día y recordatorios.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * @author Jhon Eider Andrés García Botero
 */
@WebServlet("/inicio")
class InicioServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CicloMenstrualDAO  cicloDAO;
    private RegistroSintomaDAO regSintomaDAO;
    private RecordatorioDAO    recordatorioDAO;

    @Override public void init() {
        cicloDAO        = new CicloMenstrualDAO();
        regSintomaDAO   = new RegistroSintomaDAO();
        recordatorioDAO = new RecordatorioDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        Usuaria usuaria = obtenerUsuariaSesion(req, res);
        if (usuaria == null) return;

        CicloMenstrual ultimoCiclo = cicloDAO.consultarUltimoCiclo(usuaria.getIdUsuaria());
        List<RegistroSintoma> sintomasHoy = regSintomaDAO.consultarPorFecha(
                usuaria.getIdUsuaria(), LocalDate.now());
        List<Recordatorio> recordatorios = recordatorioDAO.consultarPorUsuaria(usuaria.getIdUsuaria());

        req.setAttribute("ultimoCiclo",    ultimoCiclo);
        req.setAttribute("sintomasHoy",    sintomasHoy);
        req.setAttribute("recordatorios",  recordatorios);
        req.setAttribute("fechaHoy",       LocalDate.now().toString());
        req.getRequestDispatcher("/vistas/inicio.jsp").forward(req, res);
    }

    private Usuaria obtenerUsuariaSesion(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession sesion = req.getSession(false);
        if (sesion == null || sesion.getAttribute("usuariaActiva") == null) {
            res.sendRedirect(req.getContextPath() + "/bienvenida"); return null;
        }
        return (Usuaria) sesion.getAttribute("usuariaActiva");
    }
}

// =====================================================

/**
 * CalendarioServlet — Vista mensual del ciclo.
 * GET  /calendario → muestra el mes actual con fases coloreadas.
 * POST /calendario → cambia el mes visualizado.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
@WebServlet("/calendario")
class CalendarioServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CicloMenstrualDAO cicloDAO;

    @Override public void init() { cicloDAO = new CicloMenstrualDAO(); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        Usuaria usuaria = (Usuaria) req.getSession().getAttribute("usuariaActiva");

        // Mes a mostrar (por defecto: actual)
        int anio = LocalDate.now().getYear();
        int mes  = LocalDate.now().getMonthValue();

        String pAnio = req.getParameter("anio");
        String pMes  = req.getParameter("mes");
        if (pAnio != null && pMes != null) {
            try { anio = Integer.parseInt(pAnio); mes = Integer.parseInt(pMes); }
            catch (NumberFormatException ignored) {}
        }

        CicloMenstrual ultimoCiclo = cicloDAO.consultarUltimoCiclo(usuaria.getIdUsuaria());
        List<CicloMenstrual> historial = cicloDAO.consultarPorUsuaria(usuaria.getIdUsuaria());

        req.setAttribute("anio",         anio);
        req.setAttribute("mes",          mes);
        req.setAttribute("ultimoCiclo",  ultimoCiclo);
        req.setAttribute("historial",    historial);
        req.getRequestDispatcher("/vistas/calendario.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        // Redirige con parámetros de mes/año para cambiar el mes visible
        String anio = req.getParameter("anio");
        String mes  = req.getParameter("mes");
        res.sendRedirect(req.getContextPath() + "/calendario?anio=" + anio + "&mes=" + mes);
    }

    private boolean verificarSesion(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuariaActiva") == null) {
            res.sendRedirect(req.getContextPath() + "/bienvenida"); return false;
        }
        return true;
    }
}

// =====================================================

/**
 * CicloServlet — Registro de inicio y fin de período.
 * GET  /ciclo?accion=inicio|fin → muestra formulario
 * POST /ciclo → guarda el ciclo en la BD
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
@WebServlet("/ciclo")
class CicloServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CicloMenstrualDAO cicloDAO;

    @Override public void init() { cicloDAO = new CicloMenstrualDAO(); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        req.getRequestDispatcher("/vistas/ciclo.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        req.setCharacterEncoding("UTF-8");

        Usuaria usuaria = (Usuaria) req.getSession().getAttribute("usuariaActiva");
        String accion   = req.getParameter("accion");
        String fechaTxt = req.getParameter("fecha");
        String durCiclo = req.getParameter("duracionCiclo");
        String durPer   = req.getParameter("duracionPeriodo");
        String notas    = req.getParameter("notas");

        LocalDate fecha = LocalDate.now();
        try { if (fechaTxt != null && !fechaTxt.isEmpty()) fecha = LocalDate.parse(fechaTxt); }
        catch (DateTimeParseException ignored) {}

        if ("inicio".equals(accion)) {
            // Crear nuevo ciclo
            CicloMenstrual nuevo = new CicloMenstrual(
                usuaria.getIdUsuaria(), fecha,
                durCiclo != null ? Integer.parseInt(durCiclo) : 28,
                durPer   != null ? Integer.parseInt(durPer)   : 5
            );
            nuevo.setNotas(notas);
            int id = cicloDAO.insertar(nuevo);
            req.getSession().setAttribute("mensajeExito",
                id > 0 ? "✓ Inicio de período registrado correctamente." : "Error al registrar el período.");
        } else if ("fin".equals(accion)) {
            // Actualizar fecha fin del último ciclo
            CicloMenstrual ultimo = cicloDAO.consultarUltimoCiclo(usuaria.getIdUsuaria());
            if (ultimo != null) {
                ultimo.setFechaFin(fecha);
                cicloDAO.actualizar(ultimo);
                req.getSession().setAttribute("mensajeExito", "✓ Fin de período registrado.");
            }
        } else if ("editar".equals(accion)) {
            // Editar duración del ciclo actual
            CicloMenstrual ultimo = cicloDAO.consultarUltimoCiclo(usuaria.getIdUsuaria());
            if (ultimo != null && durCiclo != null && durPer != null) {
                ultimo.setDuracionCiclo(Integer.parseInt(durCiclo));
                ultimo.setDuracionPeriodo(Integer.parseInt(durPer));
                ultimo.setFechaInicio(fecha);
                cicloDAO.actualizar(ultimo);
                req.getSession().setAttribute("mensajeExito", "✓ Datos del ciclo actualizados.");
            }
        } else if ("eliminar".equals(accion)) {
            String idCiclo = req.getParameter("idCiclo");
            if (idCiclo != null) {
                cicloDAO.eliminar(Integer.parseInt(idCiclo));
                req.getSession().setAttribute("mensajeExito", "✓ Ciclo eliminado.");
            }
        }

        res.sendRedirect(req.getContextPath() + "/inicio");
    }

    private boolean verificarSesion(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuariaActiva") == null) {
            res.sendRedirect(req.getContextPath() + "/bienvenida"); return false;
        }
        return true;
    }
}

// =====================================================

/**
 * SintomaServlet — Registro de síntomas diarios.
 * GET  /sintoma      → lista síntomas disponibles y los del día
 * POST /sintoma      → guarda o elimina un registro de síntoma
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
@WebServlet("/sintoma")
class SintomaServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private SintomaDAO         sintomaDAO;
    private RegistroSintomaDAO regDAO;

    @Override public void init() {
        sintomaDAO = new SintomaDAO();
        regDAO     = new RegistroSintomaDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        Usuaria usuaria = (Usuaria) req.getSession().getAttribute("usuariaActiva");

        List<Sintoma>         catalogo     = sintomaDAO.consultarTodos();
        List<RegistroSintoma> sintomasHoy  = regDAO.consultarPorFecha(
                usuaria.getIdUsuaria(), LocalDate.now());

        req.setAttribute("catalogo",    catalogo);
        req.setAttribute("sintomasHoy", sintomasHoy);
        req.getRequestDispatcher("/vistas/sintoma.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        req.setCharacterEncoding("UTF-8");

        Usuaria usuaria = (Usuaria) req.getSession().getAttribute("usuariaActiva");
        String accion   = req.getParameter("accion");

        if ("registrar".equals(accion)) {
            String idSintomaTxt  = req.getParameter("idSintoma");
            String intensidadTxt = req.getParameter("intensidad");
            String fechaTxt      = req.getParameter("fecha");

            if (idSintomaTxt != null && !idSintomaTxt.isEmpty()) {
                LocalDate fecha = LocalDate.now();
                try { if (fechaTxt != null && !fechaTxt.isEmpty()) fecha = LocalDate.parse(fechaTxt); }
                catch (DateTimeParseException ignored) {}

                RegistroSintoma reg = new RegistroSintoma(
                    usuaria.getIdUsuaria(),
                    Integer.parseInt(idSintomaTxt),
                    fecha,
                    intensidadTxt != null ? Integer.parseInt(intensidadTxt) : 1
                );
                regDAO.insertar(reg);
                req.getSession().setAttribute("mensajeExito", "✓ Síntoma registrado.");
            }
        } else if ("eliminar".equals(accion)) {
            String idReg = req.getParameter("idRegistro");
            if (idReg != null) {
                regDAO.eliminar(Integer.parseInt(idReg));
                req.getSession().setAttribute("mensajeExito", "✓ Síntoma eliminado.");
            }
        }

        res.sendRedirect(req.getContextPath() + "/sintoma");
    }

    private boolean verificarSesion(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuariaActiva") == null) {
            res.sendRedirect(req.getContextPath() + "/bienvenida"); return false;
        }
        return true;
    }
}

// =====================================================

/**
 * AutocuidadoServlet — Módulo de artículos de bienestar.
 * GET /autocuidado           → lista todos los artículos
 * GET /autocuidado?categoria → filtra por categoría
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
@WebServlet("/autocuidado")
class AutocuidadoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CicloMenstrualDAO cicloDAO;

    @Override public void init() { cicloDAO = new CicloMenstrualDAO(); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        Usuaria usuaria = (Usuaria) req.getSession().getAttribute("usuariaActiva");

        String categoria    = req.getParameter("categoria");
        CicloMenstrual ciclo = cicloDAO.consultarUltimoCiclo(usuaria.getIdUsuaria());

        req.setAttribute("categoriaFiltro", categoria);
        req.setAttribute("cicloActual",     ciclo);
        req.setAttribute("faseActual", ciclo != null ? ciclo.getFaseActual() : "Fértil");
        req.getRequestDispatcher("/vistas/autocuidado.jsp").forward(req, res);
    }

    private boolean verificarSesion(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuariaActiva") == null) {
            res.sendRedirect(req.getContextPath() + "/bienvenida"); return false;
        }
        return true;
    }
}

// =====================================================

/**
 * AnalisisServlet — Estadísticas y reportes del ciclo.
 * GET /analisis → muestra gráficos y datos del historial
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
@WebServlet("/analisis")
class AnalisisServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CicloMenstrualDAO  cicloDAO;
    private RegistroSintomaDAO regSintomaDAO;

    @Override public void init() {
        cicloDAO      = new CicloMenstrualDAO();
        regSintomaDAO = new RegistroSintomaDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        Usuaria usuaria = (Usuaria) req.getSession().getAttribute("usuariaActiva");
        int idUsuaria   = usuaria.getIdUsuaria();

        List<CicloMenstrual> historialCiclos = cicloDAO.consultarPorUsuaria(idUsuaria);
        int    totalCiclos  = cicloDAO.contarCiclos(idUsuaria);
        double promedioDias = cicloDAO.calcularPromedioDuracion(idUsuaria);
        Map<String,Integer> frecuenciasSintomas = regSintomaDAO.contarFrecuencias(idUsuaria);

        // Síntomas de los últimos 30 días
        List<RegistroSintoma> sintomasRecientes = regSintomaDAO.consultarPorRango(
                idUsuaria, LocalDate.now().minusDays(30), LocalDate.now());

        req.setAttribute("historialCiclos",    historialCiclos);
        req.setAttribute("totalCiclos",        totalCiclos);
        req.setAttribute("promedioDias",       Math.round(promedioDias));
        req.setAttribute("frecuenciasSintomas",frecuenciasSintomas);
        req.setAttribute("sintomasRecientes",  sintomasRecientes);
        req.getRequestDispatcher("/vistas/analisis.jsp").forward(req, res);
    }

    private boolean verificarSesion(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuariaActiva") == null) {
            res.sendRedirect(req.getContextPath() + "/bienvenida"); return false;
        }
        return true;
    }
}

// =====================================================

/**
 * AjustesServlet — Configuración de la cuenta.
 * GET  /ajustes → muestra perfil, recordatorios y opciones
 * POST /ajustes → guarda cambios (perfil, contraseña, recordatorios)
 * Proyecto Femy — GA7-220501096-AA2-EV02
 */
@WebServlet("/ajustes")
class AjustesServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CuentaDAO      cuentaDAO;
    private UsuariaDAO     usuariaDAO;
    private RecordatorioDAO recordatorioDAO;

    @Override public void init() {
        cuentaDAO       = new CuentaDAO();
        usuariaDAO      = new UsuariaDAO();
        recordatorioDAO = new RecordatorioDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        Usuaria usuaria = (Usuaria) req.getSession().getAttribute("usuariaActiva");
        List<Recordatorio> recordatorios = recordatorioDAO.consultarPorUsuaria(usuaria.getIdUsuaria());
        req.setAttribute("recordatorios", recordatorios);
        req.getRequestDispatcher("/vistas/ajustes.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!verificarSesion(req, res)) return;
        req.setCharacterEncoding("UTF-8");

        HttpSession sesion  = req.getSession();
        Usuaria     usuaria = (Usuaria) sesion.getAttribute("usuariaActiva");
        Cuenta      cuenta  = (Cuenta)  sesion.getAttribute("cuentaActiva");
        String      accion  = req.getParameter("accion");

        if ("perfil".equals(accion)) {
            // Actualizar datos personales
            String nombre   = req.getParameter("nombre");
            String apellido = req.getParameter("apellido");
            String fechaTxt = req.getParameter("fechaNacimiento");
            if (Validaciones.esNombreValido(nombre) && Validaciones.esNombreValido(apellido)) {
                usuaria.setNombre(nombre.trim());
                usuaria.setApellido(apellido.trim());
                if (fechaTxt != null && !fechaTxt.isEmpty()) {
                    try { usuaria.setFechaNacimiento(LocalDate.parse(fechaTxt)); }
                    catch (DateTimeParseException ignored) {}
                }
                if (usuariaDAO.actualizar(usuaria)) {
                    sesion.setAttribute("usuariaActiva", usuaria);
                    sesion.setAttribute("mensajeExito", "✓ Perfil actualizado correctamente.");
                }
            } else {
                req.setAttribute("mensajeError", "Nombre y apellido deben tener entre 2 y 50 caracteres.");
                req.getRequestDispatcher("/vistas/ajustes.jsp").forward(req, res);
                return;
            }

        } else if ("contrasena".equals(accion)) {
            // Cambiar contraseña
            String nueva       = req.getParameter("nuevaContrasena");
            String confirmar   = req.getParameter("confirmarContrasena");
            String actual      = req.getParameter("contrasenaActual");

            if (!cuenta.getContrasena().equals(actual)) {
                req.setAttribute("mensajeError", "La contraseña actual no es correcta.");
                req.getRequestDispatcher("/vistas/ajustes.jsp").forward(req, res);
                return;
            }
            if (!Validaciones.esContrasenaValida(nueva)) {
                req.setAttribute("mensajeError", Validaciones.mensajeErrorContrasena(nueva));
                req.getRequestDispatcher("/vistas/ajustes.jsp").forward(req, res);
                return;
            }
            if (!Validaciones.contrasenasCoinciden(nueva, confirmar)) {
                req.setAttribute("mensajeError", "Las contraseñas nuevas no coinciden.");
                req.getRequestDispatcher("/vistas/ajustes.jsp").forward(req, res);
                return;
            }
            if (cuentaDAO.actualizarContrasena(cuenta.getIdCuenta(), nueva)) {
                cuenta.setContrasena(nueva);
                sesion.setAttribute("cuentaActiva", cuenta);
                sesion.setAttribute("mensajeExito", "✓ Contraseña actualizada correctamente.");
            }

        } else if ("recordatorio".equals(accion)) {
            // Activar/desactivar recordatorio
            String idRec  = req.getParameter("idRecordatorio");
            String estado = req.getParameter("estado");
            if (idRec != null && estado != null) {
                recordatorioDAO.actualizarEstado(
                    Integer.parseInt(idRec), "activo".equals(estado));
                sesion.setAttribute("mensajeExito", "✓ Recordatorio actualizado.");
            }
        }

        res.sendRedirect(req.getContextPath() + "/ajustes");
    }

    private boolean verificarSesion(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuariaActiva") == null) {
            res.sendRedirect(req.getContextPath() + "/bienvenida"); return false;
        }
        return true;
    }
}

// =====================================================

/**
 * RecuperarServlet — Recuperación de contraseña.
 * GET  /recuperar → muestra formulario
 * POST /recuperar → procesa el correo
 */
@WebServlet("/recuperar")
class RecuperarServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CuentaDAO cuentaDAO;

    @Override public void init() { cuentaDAO = new CuentaDAO(); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.getRequestDispatcher("/vistas/recuperar.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String correo = req.getParameter("correo");
        if (Validaciones.esCorreoValido(correo)) {
            // Solo verificar si existe (respuesta genérica por seguridad)
            cuentaDAO.existeCorreo(correo.trim().toLowerCase());
            req.setAttribute("mensajeExito",
                "Si el correo está registrado, recibirás instrucciones de recuperación.");
        } else {
            req.setAttribute("mensajeError", "El formato del correo no es válido.");
        }
        req.getRequestDispatcher("/vistas/recuperar.jsp").forward(req, res);
    }
}

// =====================================================

/**
 * CerrarSesionServlet — Invalida la sesión HTTP.
 * GET /cerrarSesion → cierra sesión y redirige al login
 */
@WebServlet("/cerrarSesion")
class CerrarSesionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession sesion = req.getSession(false);
        if (sesion != null) sesion.invalidate();
        res.sendRedirect(req.getContextPath() + "/bienvenida");
    }
}
