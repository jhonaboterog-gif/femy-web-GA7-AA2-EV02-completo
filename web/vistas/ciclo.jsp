<%--
    ciclo.jsp - Modulo de registro de inicio/fin de periodo.
    GET  /ciclo -> muestra formulario
    POST /ciclo -> procesado por CicloServlet.doPost()
    Proyecto Femy - GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andres Garcia Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.time.LocalDate" %>
<%
    request.setAttribute("moduloActivo", "inicio");
    request.setAttribute("tituloModulo", "Femy — Registrar periodo");
    String accionParam = request.getParameter("accion");
    if (accionParam == null) accionParam = "inicio";
%>
<%@ include file="/vistas/fragmentos/encabezado.jsp" %>

<div class="modulo-encabezado">
    <h1 class="modulo-titulo">
        <%= "fin".equals(accionParam) ? "✓ Fin del periodo" : "🩸 Inicio del periodo" %>
    </h1>
    <a href="${pageContext.request.contextPath}/inicio" class="boton-secundario boton-sm">
        ← Volver
    </a>
</div>

<c:if test="${not empty mensajeError}">
    <div class="alerta alerta-error">✗ <c:out value="${mensajeError}"/></div>
</c:if>

<%-- ===================== FORMULARIO: REGISTRAR PERIODO ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">
        <%= "fin".equals(accionParam) ? "Registrar fin del periodo" : "Registrar inicio del periodo" %>
    </h3>

    <%--
        Formulario POST -> CicloServlet.doPost()
        accion: inicio | fin | editar
        Metodo POST para enviar datos al servidor
    --%>
    <form action="${pageContext.request.contextPath}/ciclo" method="POST">

        <%-- Campo oculto que indica la accion --%>
        <input type="hidden" name="accion" value="<%= accionParam %>"/>

        <div class="campo-grupo">
            <label class="campo-etiqueta">Fecha</label>
            <input type="date" name="fecha" class="campo-entrada"
                   value="<%= LocalDate.now() %>"
                   max="<%= LocalDate.now() %>"
                   required/>
        </div>

        <% if ("inicio".equals(accionParam)) { %>
        <div class="fila-campos">
            <div class="campo-grupo">
                <label class="campo-etiqueta">Duracion del ciclo (dias)</label>
                <select name="duracionCiclo" class="campo-entrada">
                    <% for (int d : new int[]{21,24,26,28,30,32,35}) { %>
                    <option value="<%= d %>" <%= d == 28 ? "selected" : "" %>><%= d %> dias</option>
                    <% } %>
                </select>
            </div>
            <div class="campo-grupo">
                <label class="campo-etiqueta">Duracion del periodo (dias)</label>
                <select name="duracionPeriodo" class="campo-entrada">
                    <% for (int d = 2; d <= 8; d++) { %>
                    <option value="<%= d %>" <%= d == 5 ? "selected" : "" %>><%= d %> dias</option>
                    <% } %>
                </select>
            </div>
        </div>

        <div class="campo-grupo">
            <label class="campo-etiqueta">Flujo</label>
            <div class="radio-grupo">
                <label class="radio-opcion"><input type="radio" name="flujo" value="leve"/>    😌 Leve</label>
                <label class="radio-opcion"><input type="radio" name="flujo" value="moderado" checked/> 😐 Moderado</label>
                <label class="radio-opcion"><input type="radio" name="flujo" value="abundante"/> 😣 Abundante</label>
            </div>
        </div>
        <% } %>

        <div class="campo-grupo">
            <label class="campo-etiqueta">Notas (opcional)</label>
            <textarea name="notas" class="campo-entrada"
                      placeholder="¿Como te sientes hoy?"
                      rows="3"
                      style="resize:vertical;"></textarea>
        </div>

        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:8px;">
            <button type="submit" class="boton-primario">
                <%= "fin".equals(accionParam) ? "Registrar fin" : "Registrar inicio" %>
            </button>
            <a href="${pageContext.request.contextPath}/inicio"
               class="boton-secundario" style="text-align:center;line-height:2.8;">
                Cancelar
            </a>
        </div>
    </form>
</div>

<%-- ===================== ACCESO RAPIDO ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Acceso rapido</h3>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
        <a href="${pageContext.request.contextPath}/ciclo?accion=inicio"
           class="boton-primario" style="text-align:center;">
            🩸 Inicio del periodo
        </a>
        <a href="${pageContext.request.contextPath}/ciclo?accion=fin"
           class="boton-secundario" style="text-align:center;">
            ✓ Fin del periodo
        </a>
    </div>
</div>

<%@ include file="/vistas/fragmentos/pie.jsp" %>
