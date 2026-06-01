<%--
    bienvenida.jsp — Módulo de inicio de sesión.
    Elementos JSP: directivas, scriptlets, expresiones, EL, JSTL.
    Formulario HTML con método POST → BienvenidaServlet.doPost()
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.femy.util.Validaciones" %>

<%-- Scriptlet: leer mensaje de registro exitoso de la sesión --%>
<%
    String mensajeRegistro = (String) session.getAttribute("mensajeRegistro");
    if (mensajeRegistro != null) session.removeAttribute("mensajeRegistro");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Femy — Bienvenida</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css"/>
</head>
<body class="pagina-auth">

<div class="auth-contenedor">

    <!-- PANEL IZQUIERDO: presentación -->
    <div class="auth-panel-izq">
        <div class="auth-panel-contenido">
            <div class="auth-logo-emoji">🌸</div>
            <h1 class="auth-logo-nombre">Femy</h1>
            <p class="auth-eslogan">Tu ciclo, tu historia, tu bienestar</p>
            <p class="auth-descripcion">
                Acompañamos a cada usuaria a comprender y amar cada fase de su ciclo menstrual con seguimiento personalizado y privado.
            </p>
            <div class="auth-caracteristicas">
                <div class="auth-caract-item">✓ Seguimiento del ciclo menstrual</div>
                <div class="auth-caract-item">✓ Registro diario de síntomas</div>
                <div class="auth-caract-item">✓ Recordatorios personalizados</div>
                <div class="auth-caract-item">✓ Análisis y estadísticas del ciclo</div>
                <div class="auth-caract-item">✓ Artículos de autocuidado</div>
            </div>
        </div>
    </div>

    <!-- PANEL DERECHO: formulario -->
    <div class="auth-panel-der">

        <%-- Alerta de registro exitoso (EL + JSTL) --%>
        <% if (mensajeRegistro != null) { %>
        <div class="alerta alerta-exito">
            ✓ <%= Validaciones.escaparHtml(mensajeRegistro) %>
        </div>
        <% } %>

        <%-- Alerta de error (Expression Language) --%>
        <c:if test="${not empty mensajeError}">
            <div class="alerta alerta-error">✗ <c:out value="${mensajeError}"/></div>
        </c:if>

        <div class="auth-form-encabezado">
            <h2>¡Te damos la bienvenida!</h2>
            <p>Ingresa tus datos para continuar</p>
        </div>

        <%-- =============================================
             FORMULARIO DE INICIO DE SESIÓN
             Método POST → BienvenidaServlet.doPost()
             ============================================= --%>
        <form action="${pageContext.request.contextPath}/bienvenida"
              method="POST"
              id="formLogin"
              novalidate>

            <div class="campo-grupo">
                <label for="correo" class="campo-etiqueta">Correo electrónico</label>
                <%-- Expresión JSP para repoblar el campo tras error --%>
                <input type="email"
                       id="correo"
                       name="correo"
                       class="campo-entrada"
                       placeholder="tu@correo.com"
                       value="<%= request.getAttribute("correoIngresado") != null
                                  ? Validaciones.escaparHtml((String)request.getAttribute("correoIngresado")) : "" %>"
                       required
                       autocomplete="email"/>
            </div>

            <div class="campo-grupo">
                <label for="contrasena" class="campo-etiqueta">Contraseña</label>
                <div class="campo-con-icono">
                    <input type="password"
                           id="contrasena"
                           name="contrasena"
                           class="campo-entrada"
                           placeholder="••••••••"
                           required
                           autocomplete="current-password"/>
                    <button type="button" class="btn-ojo"
                            onclick="alternarContrasena('contrasena',this)">👁</button>
                </div>
            </div>

            <div class="campo-enlace-derecha">
                <a href="${pageContext.request.contextPath}/recuperar" class="enlace-texto">
                    ¿Olvidaste tu contraseña?
                </a>
            </div>

            <button type="submit" class="boton-primario boton-bloque">
                Iniciar sesión
            </button>
        </form>

        <div class="auth-separador"><span>¿No tienes cuenta?</span></div>

        <a href="${pageContext.request.contextPath}/registro"
           class="boton-secundario boton-bloque">
            Crear cuenta nueva
        </a>

        <p class="pie-legal">
            <%-- Expresión JSP: año dinámico --%>
            Femy © <%= java.time.LocalDate.now().getYear() %> ·
            <a href="#">Privacidad</a> · <a href="#">Términos</a>
        </p>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/femy.js"></script>
</body>
</html>
