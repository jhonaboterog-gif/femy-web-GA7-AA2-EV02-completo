<%--
    inicio.jsp — Dashboard principal. Muestra resumen del ciclo activo.
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.femy.modelo.*,java.time.LocalDate,java.time.format.DateTimeFormatter" %>
<%
    request.setAttribute("moduloActivo", "inicio");
    request.setAttribute("tituloModulo", "Femy — Hoy");
    CicloMenstrual ciclo = (CicloMenstrual) request.getAttribute("ultimoCiclo");
%>
<%@ include file="/vistas/fragmentos/encabezado.jsp" %>

<div class="modulo-encabezado">
    <div>
        <h1 class="modulo-titulo">
            Hola, <%= _u.getNombre() %> 👋
        </h1>
        <%-- Expresión JSP: fecha formateada --%>
        <p class="modulo-subtitulo">
            <%= LocalDate.now().format(DateTimeFormatter.ofPattern("EEEE, d 'de' MMMM 'de' yyyy",
                new java.util.Locale("es","CO"))) %>
        </p>
    </div>
    <div style="display:flex;gap:10px;">
        <a href="${pageContext.request.contextPath}/ajustes" class="btn-icono-enc" title="Ajustes">⚙️</a>
    </div>
</div>

<%-- ===================== TARJETA PRINCIPAL DEL CICLO ===================== --%>
<% if (ciclo != null) { %>
<div class="tarjeta-ciclo-principal">
    <div class="ciclo-estado-chip"><%= ciclo.getFaseActual() %></div>

    <%-- Días para el próximo período --%>
    <div class="ciclo-dias-numero">
        <% long diasRestantes = ciclo.getDiasParaProximoPeriodo(); %>
        <%= diasRestantes > 0 ? diasRestantes : 0 %>
        <span class="ciclo-dias-label">días para el próximo período</span>
    </div>

    <div class="ciclo-fecha-ref">
        Inicio: <%= ciclo.getFechaInicio() %>
        <% if (ciclo.getFechaFin() != null) { %>
            · Fin: <%= ciclo.getFechaFin() %>
        <% } %>
    </div>

    <%-- Barra de progreso del ciclo --%>
    <%
        long diaActual = ciclo.getDiaDelCiclo();
        int  porcentaje = (int) Math.min(100, (diaActual * 100) / ciclo.getDuracionCiclo());
    %>
    <div class="ciclo-progreso-wrap">
        <div class="ciclo-progreso-labels">
            <span>Día <%= diaActual %> de <%= ciclo.getDuracionCiclo() %></span>
            <span><%= porcentaje %>%</span>
        </div>
        <div class="ciclo-progreso-barra">
            <div class="ciclo-progreso-fill" style="width:<%= porcentaje %>%"></div>
        </div>
    </div>
</div>
<% } else { %>
<div class="tarjeta-vacia">
    <div class="tarjeta-vacia-icono">📅</div>
    <p>Aún no tienes un período registrado.</p>
    <a href="${pageContext.request.contextPath}/ciclo?accion=inicio"
       class="boton-primario" style="margin-top:16px;">
        Registrar inicio del período
    </a>
</div>
<% } %>

<%-- ===================== BOTONES DE ACCIÓN ===================== --%>
<div class="botones-periodo-grid">
    <form action="${pageContext.request.contextPath}/ciclo" method="POST">
        <input type="hidden" name="accion" value="inicio"/>
        <input type="hidden" name="fecha" value="<%= LocalDate.now() %>"/>
        <button type="submit" class="btn-periodo btn-inicio-periodo">
            🩸 Inicio del período
        </button>
    </form>
    <form action="${pageContext.request.contextPath}/ciclo" method="POST">
        <input type="hidden" name="accion" value="fin"/>
        <input type="hidden" name="fecha" value="<%= LocalDate.now() %>"/>
        <button type="submit" class="btn-periodo btn-fin-periodo">
            ✓ Fin del período
        </button>
    </form>
</div>

<%-- ===================== FASES DEL CICLO ===================== --%>
<% if (ciclo != null) {
    LocalDate hoy = LocalDate.now();
    LocalDate proximoPeriodo = ciclo.getFechaInicio().plusDays(ciclo.getDuracionCiclo());
    LocalDate inicioFertil   = ciclo.getFechaInicio().plusDays(ciclo.getDuracionPeriodo() + 5);
    LocalDate ovulacion      = ciclo.getFechaInicio().plusDays(ciclo.getDuracionCiclo() / 2 - 1);
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("d 'de' MMM", new java.util.Locale("es","CO"));
%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Fase del ciclo</h3>
    <div class="fases-lista">
        <div class="fase-item fase-fertil">
            <div class="fase-punto" style="background:#1A6B40;"></div>
            <div class="fase-info">
                <span class="fase-nombre">Período fértil</span>
                <span class="fase-fecha"><%= inicioFertil.format(fmt) %></span>
            </div>
        </div>
        <div class="fase-item fase-ovulacion">
            <div class="fase-punto" style="background:#B8860B;"></div>
            <div class="fase-info">
                <span class="fase-nombre">Ovulación</span>
                <span class="fase-fecha"><%= ovulacion.format(fmt) %></span>
            </div>
        </div>
        <div class="fase-item fase-periodo">
            <div class="fase-punto" style="background:#E8527A;"></div>
            <div class="fase-info">
                <span class="fase-nombre">Próximo período</span>
                <span class="fase-fecha"><%= proximoPeriodo.format(fmt) %></span>
            </div>
        </div>
    </div>
</div>
<% } %>

<%-- ===================== SÍNTOMAS DE HOY ===================== --%>
<div class="tarjeta">
    <div class="tarjeta-header">
        <h3 class="tarjeta-titulo">Síntomas de hoy</h3>
        <a href="${pageContext.request.contextPath}/sintoma" class="enlace-texto">Ver todos</a>
    </div>

    <%-- JSTL c:choose para condicional --%>
    <c:choose>
        <c:when test="${empty sintomasHoy}">
            <p class="texto-vacio">No hay síntomas registrados hoy.</p>
            <a href="${pageContext.request.contextPath}/sintoma"
               class="boton-secundario" style="margin-top:12px;display:inline-block;">
                + Registrar síntoma
            </a>
        </c:when>
        <c:otherwise>
            <div class="chips-sintomas">
                <%-- JSTL c:forEach para iterar --%>
                <c:forEach var="sint" items="${sintomasHoy}">
                    <div class="chip-sintoma">
                        <span><c:out value="${sint.iconoSintoma}"/></span>
                        <span><c:out value="${sint.nombreSintoma}"/></span>
                        <span class="chip-intensidad"><c:out value="${sint.obtenerEtiquetaIntensidad()}"/></span>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%-- ===================== RECORDATORIOS ACTIVOS ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Recordatorios activos</h3>
    <c:choose>
        <c:when test="${empty recordatorios}">
            <p class="texto-vacio">No hay recordatorios configurados.</p>
        </c:when>
        <c:otherwise>
            <div class="recordatorios-lista">
                <c:forEach var="rec" items="${recordatorios}">
                    <c:if test="${rec.activo}">
                        <div class="recordatorio-item">
                            <span class="rec-icono">🔔</span>
                            <span class="rec-nombre"><c:out value="${rec.obtenerEtiqueta()}"/></span>
                            <span class="rec-hora"><c:out value="${rec.horaNotificacion}"/></span>
                        </div>
                    </c:if>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="/vistas/fragmentos/pie.jsp" %>
