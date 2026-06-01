<%--
    sintoma.jsp — Módulo de registro de síntomas diarios.
    GET  /sintoma → muestra catálogo y síntomas del día
    POST /sintoma → registrar o eliminar síntoma (SintomaServlet)
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.time.LocalDate,java.time.format.*,java.util.Locale" %>
<%
    request.setAttribute("moduloActivo", "sintoma");
    request.setAttribute("tituloModulo", "Femy — Síntomas");
    String hoy = LocalDate.now().format(DateTimeFormatter.ofPattern("d 'de' MMMM", new Locale("es","CO")));
%>
<%@ include file="/vistas/fragmentos/encabezado.jsp" %>

<div class="modulo-encabezado">
    <h1 class="modulo-titulo">💊 Síntomas</h1>
    <p class="modulo-subtitulo"><%= hoy %></p>
</div>

<%-- ===================== SÍNTOMAS DE HOY ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Registrados hoy</h3>
    <c:choose>
        <c:when test="${empty sintomasHoy}">
            <p class="texto-vacio">No hay síntomas registrados para hoy.</p>
        </c:when>
        <c:otherwise>
            <div class="sint-hoy-lista">
                <c:forEach var="reg" items="${sintomasHoy}">
                    <div class="sint-hoy-item">
                        <span class="sint-icono"><c:out value="${reg.iconoSintoma}"/></span>
                        <div class="sint-info">
                            <span class="sint-nombre"><c:out value="${reg.nombreSintoma}"/></span>
                            <span class="sint-intensidad sint-int-<c:out value="${reg.intensidad}"/>">
                                <c:out value="${reg.obtenerEtiquetaIntensidad()}"/>
                            </span>
                        </div>
                        <%-- Formulario POST para eliminar un síntoma --%>
                        <form action="${pageContext.request.contextPath}/sintoma"
                              method="POST" style="display:inline;">
                            <input type="hidden" name="accion"     value="eliminar"/>
                            <input type="hidden" name="idRegistro" value="${reg.idRegistro}"/>
                            <button type="submit" class="btn-eliminar"
                                    onclick="return confirm('¿Eliminar este síntoma?')">✕</button>
                        </form>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%-- ===================== REGISTRAR NUEVO SÍNTOMA ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Registrar síntoma</h3>

    <%-- Formulario POST → SintomaServlet.doPost() accion=registrar --%>
    <form action="${pageContext.request.contextPath}/sintoma"
          method="POST" id="formSintoma">
        <input type="hidden" name="accion" value="registrar"/>

        <div class="campo-grupo">
            <label class="campo-etiqueta">Fecha</label>
            <input type="date" name="fecha" class="campo-entrada"
                   value="<%= LocalDate.now() %>"
                   max="<%= LocalDate.now() %>"/>
        </div>

        <div class="campo-grupo">
            <label class="campo-etiqueta">Síntoma <span class="req">*</span></label>
            <select name="idSintoma" class="campo-entrada" required>
                <option value="">— Selecciona un síntoma —</option>
                <%-- JSTL para iterar el catálogo --%>
                <c:forEach var="sint" items="${catalogo}">
                    <option value="${sint.idSintoma}">
                        <c:out value="${sint.icono}"/> <c:out value="${sint.nombre}"/>
                        (<c:out value="${sint.categoria}"/>)
                    </option>
                </c:forEach>
            </select>
        </div>

        <div class="campo-grupo">
            <label class="campo-etiqueta">Intensidad</label>
            <div class="radio-grupo">
                <label class="radio-opcion">
                    <input type="radio" name="intensidad" value="1" checked/>
                    <span>😌 Leve</span>
                </label>
                <label class="radio-opcion">
                    <input type="radio" name="intensidad" value="2"/>
                    <span>😣 Moderado</span>
                </label>
                <label class="radio-opcion">
                    <input type="radio" name="intensidad" value="3"/>
                    <span>😖 Intenso</span>
                </label>
            </div>
        </div>

        <button type="submit" class="boton-primario boton-bloque">
            Registrar síntoma
        </button>
    </form>
</div>

<%-- ===================== CATÁLOGO COMPLETO ===================== --%>
<div class="tarjeta">
    <h3 class="tarjeta-titulo">Catálogo de síntomas disponibles</h3>

    <%-- Agrupar por categoría con JSTL --%>
    <c:set var="categoriaActual" value=""/>
    <c:forEach var="sint" items="${catalogo}">
        <c:if test="${sint.categoria != categoriaActual}">
            <c:set var="categoriaActual" value="${sint.categoria}"/>
            <div class="catalogo-categoria"><c:out value="${sint.categoria}"/></div>
        </c:if>
        <div class="catalogo-item">
            <span class="sint-icono"><c:out value="${sint.icono}"/></span>
            <span><c:out value="${sint.nombre}"/></span>
        </div>
    </c:forEach>
</div>

<%@ include file="/vistas/fragmentos/pie.jsp" %>
