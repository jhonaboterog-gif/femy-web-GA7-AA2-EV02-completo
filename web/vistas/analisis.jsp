<%--
    analisis.jsp — Módulo de análisis y estadísticas del ciclo.
    GET /analisis → muestra historial, promedios y frecuencia de síntomas.
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.femy.modelo.*,java.util.*,java.time.LocalDate" %>
<%
    request.setAttribute("moduloActivo", "analisis");
    request.setAttribute("tituloModulo", "Femy — Análisis");

    int    totalCiclos  = (Integer) request.getAttribute("totalCiclos");
    long   promDias     = (Long)    request.getAttribute("promedioDias");
    @SuppressWarnings("unchecked")
    Map<String,Integer> frecuencias = (Map<String,Integer>) request.getAttribute("frecuenciasSintomas");
    int maxFrecuencia = frecuencias != null && !frecuencias.isEmpty()
                        ? Collections.max(frecuencias.values()) : 1;
%>
<%@ include file="/vistas/fragmentos/encabezado.jsp" %>

<div class="modulo-encabezado">
    <h1 class="modulo-titulo">📊 Análisis</h1>
    <button onclick="exportarReporte()" class="btn-exportar">↓ Exportar</button>
</div>

<%-- ===================== ESTADÍSTICAS RÁPIDAS ===================== --%>
<div class="stats-grilla">
    <div class="stat-card" style="border-top:4px solid #9B4DC4;">
        <div class="stat-numero" style="color:#9B4DC4;"><%= totalCiclos %></div>
        <div class="stat-unidad" style="color:#9B4DC4;">ciclos</div>
        <div class="stat-label">Registrados</div>
    </div>
    <div class="stat-card" style="border-top:4px solid #E8527A;">
        <div class="stat-numero" style="color:#E8527A;"><%= promDias %></div>
        <div class="stat-unidad" style="color:#E8527A;">días</div>
        <div class="stat-label">Promedio del ciclo</div>
    </div>
    <div class="stat-card" style="border-top:4px solid #1A6B40;">
        <div class="stat-numero" style="color:#1A6B40;"><%= frecuencias != null ? frecuencias.size() : 0 %></div>
        <div class="stat-unidad" style="color:#1A6B40;">tipos</div>
        <div class="stat-label">Síntomas distintos</div>
    </div>
    <div class="stat-card" style="border-top:4px solid #B8860B;">
        <div class="stat-numero" style="color:#B8860B;"><%= LocalDate.now().getYear() %></div>
        <div class="stat-unidad" style="color:#B8860B;">año</div>
        <div class="stat-label">Período de seguimiento</div>
    </div>
</div>

<%-- ===================== GRÁFICO DE CICLOS (SVG) ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Duración de mis ciclos</h3>
    <%
        @SuppressWarnings("unchecked")
        List<CicloMenstrual> historial = (List<CicloMenstrual>) request.getAttribute("historialCiclos");

        // Generar datos para el gráfico
        List<Integer> duraciones = new ArrayList<>();
        List<String>  etiquetas  = new ArrayList<>();

        if (historial != null && !historial.isEmpty()) {
            int limite = Math.min(6, historial.size());
            for (int i = limite - 1; i >= 0; i--) {
                CicloMenstrual c = historial.get(i);
                duraciones.add(c.getDuracionCiclo());
                etiquetas.add("C" + (historial.size() - i));
            }
        } else {
            // Datos de ejemplo
            int[] ejDur = {28, 30, 27, 29, 28, 26};
            String[] ejEtq = {"C1","C2","C3","C4","C5","C6"};
            for (int i = 0; i < 6; i++) { duraciones.add(ejDur[i]); etiquetas.add(ejEtq[i]); }
        }

        int n = duraciones.size();
        int svgW = 560, svgH = 180;
        int padX = 40, padY = 20;
        int grafW = svgW - padX * 2;
        int grafH = svgH - padY * 2;
        int maxD = duraciones.stream().max(Integer::compareTo).orElse(35) + 3;
        int minD = duraciones.stream().min(Integer::compareTo).orElse(20) - 3;

        StringBuilder path    = new StringBuilder();
        StringBuilder puntos  = new StringBuilder();
        StringBuilder textos  = new StringBuilder();

        for (int i = 0; i < n; i++) {
            int x = padX + (n == 1 ? grafW / 2 : (i * grafW / (n - 1)));
            int y = padY + grafH - ((duraciones.get(i) - minD) * grafH / (maxD - minD));
            path.append(i == 0 ? "M" : "L").append(" ").append(x).append(" ").append(y).append(" ");
            puntos.append("<circle cx='").append(x).append("' cy='").append(y)
                  .append("' r='5' fill='#9B4DC4' stroke='white' stroke-width='2'/>");
            textos.append("<text x='").append(x).append("' y='").append(svgH - 4)
                  .append("' text-anchor='middle' style='font-size:11px;fill:#6B7280;font-family:DM Sans,sans-serif;'>")
                  .append(etiquetas.get(i)).append("</text>");
            textos.append("<text x='").append(x).append("' y='").append(y - 8)
                  .append("' text-anchor='middle' style='font-size:10px;fill:#7B2D9E;font-weight:700;font-family:DM Sans,sans-serif;'>")
                  .append(duraciones.get(i)).append("d</text>");
        }

        // Línea de promedio
        int yProm = padY + grafH - (((int)promDias - minD) * grafH / (maxD - minD));
    %>
    <div style="overflow-x:auto;">
        <svg viewBox="0 0 <%= svgW %> <%= svgH %>" xmlns="http://www.w3.org/2000/svg"
             style="width:100%;min-width:300px;">
            <defs>
                <linearGradient id="gradArea" x1="0%" y1="0%" x2="0%" y2="100%">
                    <stop offset="0%"   style="stop-color:#C97FE8;stop-opacity:0.2"/>
                    <stop offset="100%" style="stop-color:#C97FE8;stop-opacity:0.01"/>
                </linearGradient>
            </defs>
            <!-- Líneas de referencia -->
            <line x1="<%= padX %>" y1="<%= padY %>"      x2="<%= svgW-padX %>" y2="<%= padY %>"      stroke="#F3E8FF" stroke-width="1"/>
            <line x1="<%= padX %>" y1="<%= padY+grafH/2 %>" x2="<%= svgW-padX %>" y2="<%= padY+grafH/2 %>" stroke="#F3E8FF" stroke-width="1"/>
            <!-- Línea promedio -->
            <line x1="<%= padX %>" y1="<%= yProm %>" x2="<%= svgW-padX %>" y2="<%= yProm %>"
                  stroke="#FFD97D" stroke-width="1.5" stroke-dasharray="6,4"/>
            <text x="<%= svgW-padX+4 %>" y="<%= yProm+4 %>"
                  style="font-size:10px;fill:#B8860B;font-family:DM Sans,sans-serif;">
                prom <%= promDias %>d
            </text>
            <!-- Área rellena -->
            <path d="<%= path %>L<%= svgW-padX %> <%= padY+grafH %> L<%= padX %> <%= padY+grafH %> Z"
                  fill="url(#gradArea)"/>
            <!-- Línea de la curva -->
            <path d="<%= path %>" fill="none" stroke="#C97FE8" stroke-width="2.5"
                  stroke-linejoin="round" stroke-linecap="round"/>
            <!-- Puntos y etiquetas -->
            <%= puntos %>
            <%= textos %>
        </svg>
    </div>
</div>

<%-- ===================== HISTORIAL DE CICLOS ===================== --%>
<div class="tarjeta">
    <div class="tarjeta-header">
        <h3 class="tarjeta-titulo">Historial de ciclos <%= LocalDate.now().getYear() %></h3>
        <span class="badge-contador"><%= totalCiclos %> ciclos</span>
    </div>

    <c:choose>
        <c:when test="${empty historialCiclos}">
            <p class="texto-vacio">No hay ciclos registrados aún.</p>
        </c:when>
        <c:otherwise>
            <div class="historial-analisis">
                <c:forEach var="cicloH" items="${historialCiclos}" varStatus="st">
                    <div class="historial-an-item">
                        <div class="hist-indicador"
                             style="background:hsl(<%= (int)(Math.random()*360) %>,60%,60%);"></div>
                        <div class="hist-info">
                            <div class="hist-fechas">
                                <c:out value="${cicloH.fechaInicio}"/>
                                <c:if test="${cicloH.fechaFin != null}">
                                    — <c:out value="${cicloH.fechaFin}"/>
                                </c:if>
                            </div>
                            <div class="hist-detalle">
                                <c:out value="${cicloH.duracionPeriodo}"/> días de período
                                · Ciclo de <c:out value="${cicloH.duracionCiclo}"/> días
                            </div>
                        </div>
                        <div class="hist-barra-wrap">
                            <div class="hist-barra"
                                 style="width:<c:out value="${cicloH.duracionPeriodo * 8}"/>px;
                                        background:#E8527A30;
                                        border-left:3px solid #E8527A;">
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%-- ===================== SÍNTOMAS MÁS FRECUENTES ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Síntomas más frecuentes</h3>
    <% if (frecuencias == null || frecuencias.isEmpty()) { %>
        <p class="texto-vacio">Aún no hay síntomas registrados.</p>
    <% } else { %>
        <div class="frecuencias-lista">
            <% for (Map.Entry<String,Integer> entry : frecuencias.entrySet()) {
                int porcentaje = (int)((entry.getValue() * 100.0) / maxFrecuencia);
            %>
            <div class="frec-item">
                <div class="frec-nombre"><%= entry.getKey() %></div>
                <div class="frec-barra-track">
                    <div class="frec-barra-fill" style="width:<%= porcentaje %>%;"></div>
                </div>
                <div class="frec-valor"><%= entry.getValue() %>x</div>
            </div>
            <% } %>
        </div>
    <% } %>
</div>

<%-- ===================== SÍNTOMAS RECIENTES ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Síntomas últimos 30 días</h3>
    <c:choose>
        <c:when test="${empty sintomasRecientes}">
            <p class="texto-vacio">No hay registros en los últimos 30 días.</p>
        </c:when>
        <c:otherwise>
            <div class="sint-recientes-lista">
                <c:forEach var="sr" items="${sintomasRecientes}">
                    <div class="sint-rec-item">
                        <span class="sint-rec-fecha"><c:out value="${sr.fecha}"/></span>
                        <span class="sint-rec-icono"><c:out value="${sr.iconoSintoma}"/></span>
                        <span class="sint-rec-nombre"><c:out value="${sr.nombreSintoma}"/></span>
                        <span class="sint-rec-int sint-int-<c:out value="${sr.intensidad}"/>">
                            <c:out value="${sr.obtenerEtiquetaIntensidad()}"/>
                        </span>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
function exportarReporte() {
    const lineas = [
        'REPORTE FEMY - ' + new Date().toLocaleDateString('es-CO', {dateStyle:'long'}),
        '='.repeat(50),
        'Ciclos registrados: <%= totalCiclos %>',
        'Promedio duración ciclo: <%= promDias %> días',
        '',
        'Generado por Femy App - GA7-220501096-AA2-EV02'
    ];
    const blob = new Blob([lineas.join('\n')], {type:'text/plain;charset=utf-8'});
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = 'femy-reporte-' + new Date().toISOString().split('T')[0] + '.txt';
    a.click();
}
</script>

<%@ include file="/vistas/fragmentos/pie.jsp" %>
