<%--
    calendario.jsp — Vista mensual del ciclo con colores por fase.
    GET  /calendario          → mes actual
    POST /calendario          → cambiar mes (prev/next)
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.femy.modelo.*,java.time.*,java.time.format.*,java.util.*" %>
<%
    request.setAttribute("moduloActivo",  "calendario");
    request.setAttribute("tituloModulo",  "Femy — Calendario");

    // Leer mes y año del request
    int anio = (Integer) request.getAttribute("anio");
    int mes  = (Integer) request.getAttribute("mes");
    CicloMenstrual ciclo = (CicloMenstrual) request.getAttribute("ultimoCiclo");

    // Calcular navegación de mes
    YearMonth mesActual  = YearMonth.of(anio, mes);
    YearMonth mesPrevio  = mesActual.minusMonths(1);
    YearMonth mesSiguiente = mesActual.plusMonths(1);

    // Primer día del mes y días totales
    LocalDate primerDia   = mesActual.atDay(1);
    int       diaSemana   = primerDia.getDayOfWeek().getValue() % 7; // 0=Dom
    int       diasMes     = mesActual.lengthOfMonth();

    // Calcular rangos de fases del ciclo
    LocalDate fechaInicioCiclo = ciclo != null ? ciclo.getFechaInicio() : null;
    int durCiclo  = ciclo != null ? ciclo.getDuracionCiclo()  : 28;
    int durPeriodo = ciclo != null ? ciclo.getDuracionPeriodo(): 5;

    String[] nombresMeses = {"","Enero","Febrero","Marzo","Abril","Mayo","Junio",
                              "Julio","Agosto","Septiembre","Octubre","Noviembre","Diciembre"};
    String[] diasSemana   = {"Dom","Lun","Mar","Mié","Jue","Vie","Sáb"};
%>
<%@ include file="/vistas/fragmentos/encabezado.jsp" %>

<div class="modulo-encabezado">
    <h1 class="modulo-titulo">Calendario</h1>
</div>

<!-- LEYENDA -->
<div class="leyenda-calendario">
    <div class="leyenda-item"><span class="leyenda-punto" style="background:#E8527A;"></span>Período</div>
    <div class="leyenda-item"><span class="leyenda-punto" style="background:#A8E6CF;"></span>Fértil</div>
    <div class="leyenda-item"><span class="leyenda-punto" style="background:#FFD97D;"></span>Ovulación</div>
    <div class="leyenda-item"><span class="leyenda-punto" style="background:#EDD5F8;"></span>Premenstrual</div>
</div>

<div class="tarjeta">
    <!-- Navegación del mes -->
    <div class="cal-nav">
        <form action="${pageContext.request.contextPath}/calendario" method="POST" style="display:inline;">
            <input type="hidden" name="anio" value="<%= mesPrevio.getYear() %>"/>
            <input type="hidden" name="mes"  value="<%= mesPrevio.getMonthValue() %>"/>
            <button type="submit" class="cal-nav-btn">←</button>
        </form>

        <h2 class="cal-titulo-mes">
            <%= nombresMeses[mes] %> <%= anio %>
        </h2>

        <form action="${pageContext.request.contextPath}/calendario" method="POST" style="display:inline;">
            <input type="hidden" name="anio" value="<%= mesSiguiente.getYear() %>"/>
            <input type="hidden" name="mes"  value="<%= mesSiguiente.getMonthValue() %>"/>
            <button type="submit" class="cal-nav-btn">→</button>
        </form>
    </div>

    <!-- Cabecera días de la semana -->
    <div class="cal-grilla-header">
        <% for (String d : diasSemana) { %><div class="cal-dia-nombre"><%= d %></div><% } %>
    </div>

    <!-- Grilla de días -->
    <div class="cal-grilla">
        <%-- Celdas vacías al inicio --%>
        <% for (int v = 0; v < diaSemana; v++) { %><div class="cal-celda vacia"></div><% } %>

        <%-- Días del mes --%>
        <% for (int d = 1; d <= diasMes; d++) {
            LocalDate fecha = LocalDate.of(anio, mes, d);
            boolean esHoy   = fecha.equals(LocalDate.now());

            // Determinar fase del día
            String claseExtra = "";
            String tooltip    = "";

            if (fechaInicioCiclo != null) {
                // Buscar el ciclo más cercano por iteración hacia atrás
                LocalDate base = fechaInicioCiclo;
                while (base.plusDays(durCiclo).isBefore(fecha) ||
                       base.plusDays(durCiclo).isEqual(fecha)) {
                    base = base.plusDays(durCiclo);
                }
                long diasDesde = ChronoUnit.DAYS.between(base, fecha);

                if (diasDesde >= 0 && diasDesde < durPeriodo) {
                    claseExtra = "cal-periodo"; tooltip = "Período";
                } else if (diasDesde >= durPeriodo + 5 && diasDesde <= durCiclo / 2) {
                    claseExtra = "cal-fertil"; tooltip = "Período fértil";
                } else if (diasDesde == durCiclo / 2 + 1) {
                    claseExtra = "cal-ovulacion"; tooltip = "Ovulación";
                } else if (diasDesde >= durCiclo - 4 && diasDesde < durCiclo) {
                    claseExtra = "cal-premenstrual"; tooltip = "Premenstrual";
                }
            }
        %>
        <div class="cal-celda <%= claseExtra %> <%= esHoy ? "cal-hoy" : "" %>"
             title="<%= tooltip %>">
            <span class="cal-dia-numero"><%= d %></span>
            <% if (!claseExtra.isEmpty()) { %><span class="cal-indicador"></span><% } %>
        </div>
        <% } %>
    </div>
</div>

<!-- HISTORIAL DE CICLOS -->
<div class="tarjeta">
    <div class="tarjeta-header">
        <h3 class="tarjeta-titulo">Historial de ciclos</h3>
        <a href="${pageContext.request.contextPath}/ciclo" class="enlace-texto">+ Nuevo</a>
    </div>

    <c:choose>
        <c:when test="${empty historial}">
            <p class="texto-vacio">No hay ciclos registrados aún.</p>
        </c:when>
        <c:otherwise>
            <div class="historial-lista">
                <c:forEach var="c" items="${historial}" varStatus="st">
                    <div class="historial-item">
                        <div class="historial-num">Ciclo <%= st.count %></div>
                        <div class="historial-fechas">
                            <c:out value="${c.fechaInicio}"/>
                            <c:if test="${c.fechaFin != null}"> — <c:out value="${c.fechaFin}"/></c:if>
                        </div>
                        <div class="historial-acciones">
                            <form action="${pageContext.request.contextPath}/ciclo"
                                  method="POST" style="display:inline;">
                                <input type="hidden" name="accion"  value="eliminar"/>
                                <input type="hidden" name="idCiclo" value="${c.idCiclo}"/>
                                <button type="submit" class="btn-eliminar"
                                        onclick="return confirm('¿Eliminar este ciclo?')">🗑</button>
                            </form>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<!-- FORMULARIO: EDITAR PERÍODO -->
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Editar datos del ciclo</h3>
    <form action="${pageContext.request.contextPath}/ciclo" method="POST">
        <input type="hidden" name="accion" value="editar"/>
        <div class="fila-campos">
            <div class="campo-grupo">
                <label class="campo-etiqueta">Duración del ciclo (días)</label>
                <input type="number" name="duracionCiclo" class="campo-entrada"
                       min="21" max="45"
                       value="<%= ciclo != null ? ciclo.getDuracionCiclo() : 28 %>"/>
            </div>
            <div class="campo-grupo">
                <label class="campo-etiqueta">Duración del período (días)</label>
                <input type="number" name="duracionPeriodo" class="campo-entrada"
                       min="2" max="10"
                       value="<%= ciclo != null ? ciclo.getDuracionPeriodo() : 5 %>"/>
            </div>
        </div>
        <div class="campo-grupo">
            <label class="campo-etiqueta">Fecha de inicio</label>
            <input type="date" name="fecha" class="campo-entrada"
                   value="<%= ciclo != null ? ciclo.getFechaInicio() : LocalDate.now() %>"/>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:16px;">
            <button type="submit" class="boton-primario">Guardar</button>
            <a href="${pageContext.request.contextPath}/inicio"
               class="boton-secundario" style="text-align:center;line-height:2.8;">Regresar</a>
        </div>
    </form>
</div>

<%@ include file="/vistas/fragmentos/pie.jsp" %>
