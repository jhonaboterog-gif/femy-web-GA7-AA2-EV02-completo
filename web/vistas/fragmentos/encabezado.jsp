<%--
    encabezado.jsp — Fragmento de encabezado compartido entre módulos.
    Uso: <%@ include file="/vistas/fragmentos/encabezado.jsp" %>
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    // Protección de sesión en cada módulo
    if (session.getAttribute("usuariaActiva") == null) {
        response.sendRedirect(request.getContextPath() + "/bienvenida");
        return;
    }
    com.femy.modelo.Usuaria _u = (com.femy.modelo.Usuaria) session.getAttribute("usuariaActiva");
    String _modulo = (String) request.getAttribute("moduloActivo");
    if (_modulo == null) _modulo = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Femy — <%= request.getAttribute("tituloModulo") != null
        ? request.getAttribute("tituloModulo") : "Femy" %></title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css"/>
</head>
<body>

<%-- Mensajes globales de sesión --%>
<%
    String _msgExito = (String) session.getAttribute("mensajeExito");
    if (_msgExito != null) { session.removeAttribute("mensajeExito"); }
%>
<% if (_msgExito != null) { %>
<div class="toast toast-exito" id="toastGlobal">✓ <%= _msgExito %></div>
<script>setTimeout(()=>document.getElementById('toastGlobal')?.remove(), 3500);</script>
<% } %>

<!-- BARRA LATERAL DE NAVEGACIÓN -->
<nav class="nav-lateral">
    <div class="nav-logo">
        <span class="nav-logo-emoji">🌸</span>
        <span class="nav-logo-texto">Femy</span>
    </div>

    <div class="nav-usuaria">
        <div class="nav-avatar"><%= _u.getNombre().charAt(0) %></div>
        <div class="nav-usuaria-info">
            <div class="nav-usuaria-nombre"><%= _u.obtenerNombreCompleto() %></div>
            <div class="nav-usuaria-correo"><%= ((com.femy.modelo.Cuenta)session.getAttribute("cuentaActiva")).getCorreoElectronico() %></div>
        </div>
    </div>

    <ul class="nav-menu">
        <li class="nav-item <%= "inicio".equals(_modulo) ? "activo" : "" %>">
            <a href="${pageContext.request.contextPath}/inicio" class="nav-enlace">
                <span class="nav-icono">🏠</span><span class="nav-texto">Hoy</span>
            </a>
        </li>
        <li class="nav-item <%= "calendario".equals(_modulo) ? "activo" : "" %>">
            <a href="${pageContext.request.contextPath}/calendario" class="nav-enlace">
                <span class="nav-icono">📅</span><span class="nav-texto">Calendario</span>
            </a>
        </li>
        <li class="nav-item <%= "sintoma".equals(_modulo) ? "activo" : "" %>">
            <a href="${pageContext.request.contextPath}/sintoma" class="nav-enlace">
                <span class="nav-icono">💊</span><span class="nav-texto">Síntomas</span>
            </a>
        </li>
        <li class="nav-item <%= "autocuidado".equals(_modulo) ? "activo" : "" %>">
            <a href="${pageContext.request.contextPath}/autocuidado" class="nav-enlace">
                <span class="nav-icono">💜</span><span class="nav-texto">Autocuidado</span>
            </a>
        </li>
        <li class="nav-item <%= "analisis".equals(_modulo) ? "activo" : "" %>">
            <a href="${pageContext.request.contextPath}/analisis" class="nav-enlace">
                <span class="nav-icono">📊</span><span class="nav-texto">Análisis</span>
            </a>
        </li>
        <li class="nav-item <%= "ajustes".equals(_modulo) ? "activo" : "" %>">
            <a href="${pageContext.request.contextPath}/ajustes" class="nav-enlace">
                <span class="nav-icono">⚙️</span><span class="nav-texto">Ajustes</span>
            </a>
        </li>
    </ul>

    <div class="nav-pie">
        <a href="${pageContext.request.contextPath}/cerrarSesion" class="nav-cerrar">
            ↩ Cerrar sesión
        </a>
    </div>
</nav>

<!-- CONTENIDO PRINCIPAL -->
<main class="contenido-principal">
