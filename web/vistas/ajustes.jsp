<%--
    ajustes.jsp - Modulo de ajustes y configuracion de la cuenta.
    GET  /ajustes            -> muestra configuracion
    POST /ajustes?accion=X   -> guarda cambios (perfil, contrasena, recordatorio)
    Elementos JSP: scriptlets, expresiones, EL, JSTL, directivas
    Proyecto Femy - GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andres Garcia Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.femy.modelo.*,java.time.LocalDate" %>
<%
    request.setAttribute("moduloActivo", "ajustes");
    request.setAttribute("tituloModulo", "Femy — Ajustes");

    /* Scriptlet: obtener datos de sesion para precargar formularios */
    Usuaria uAjuste = (Usuaria) session.getAttribute("usuariaActiva");
    Cuenta  cAjuste = (Cuenta)  session.getAttribute("cuentaActiva");
%>
<%@ include file="/vistas/fragmentos/encabezado.jsp" %>

<div class="modulo-encabezado">
    <h1 class="modulo-titulo">⚙️ Ajustes</h1>
</div>

<%-- Mensajes de error del Servlet (EL) --%>
<c:if test="${not empty mensajeError}">
    <div class="alerta alerta-error">✗ <c:out value="${mensajeError}"/></div>
</c:if>

<%-- ===================== TARJETA DE PERFIL ===================== --%>
<%-- Expresion JSP: inicial del nombre para el avatar --%>
<div class="ajuste-perfil">
    <div class="perfil-avatar"><%= uAjuste.getNombre().charAt(0) %></div>
    <div>
        <div class="perfil-nombre"><%= uAjuste.obtenerNombreCompleto() %></div>
        <div class="perfil-correo"><%= cAjuste.getCorreoElectronico() %></div>
        <%-- Expresion JSP: estado de la cuenta --%>
        <div class="perfil-ciclo">Cuenta <%= cAjuste.getEstado() %></div>
    </div>
</div>

<%-- ===================== SECCION: EDITAR PERFIL ===================== --%>
<div class="ajuste-seccion" id="secPerfil">
    <div class="ajuste-cabecera" onclick="alternarAjuste('cuerpoPerfil')">
        <div class="ajuste-icono-titulo">
            <div class="ajuste-icono" style="background:#EDD5F8;color:#7B2D9E;">👤</div>
            <div>
                <div class="ajuste-titulo">Editar perfil</div>
                <div class="ajuste-subtitulo">Nombre, apellido y fecha de nacimiento</div>
            </div>
        </div>
        <span class="ajuste-flecha">▼</span>
    </div>
    <div class="ajuste-cuerpo" id="cuerpoPerfil">
        <%--
            Formulario POST -> AjustesServlet.doPost() accion=perfil
            Metodo POST con parametro oculto que indica la accion
        --%>
        <form action="${pageContext.request.contextPath}/ajustes" method="POST">
            <input type="hidden" name="accion" value="perfil"/>

            <div class="fila-campos">
                <div class="campo-grupo">
                    <label class="campo-etiqueta">Nombre</label>
                    <%-- Expresion JSP: precargar valor actual --%>
                    <input type="text" name="nombre" class="campo-entrada"
                           value="<%= uAjuste.getNombre() %>" required maxlength="50"/>
                </div>
                <div class="campo-grupo">
                    <label class="campo-etiqueta">Apellido</label>
                    <input type="text" name="apellido" class="campo-entrada"
                           value="<%= uAjuste.getApellido() %>" required maxlength="50"/>
                </div>
            </div>

            <div class="campo-grupo">
                <label class="campo-etiqueta">Fecha de nacimiento</label>
                <input type="date" name="fechaNacimiento" class="campo-entrada"
                       value="<%= uAjuste.getFechaNacimiento() != null ?
                                  uAjuste.getFechaNacimiento().toString() : "" %>"
                       max="<%= LocalDate.now() %>"/>
            </div>

            <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:8px;">
                <button type="submit" class="boton-primario">Guardar cambios</button>
                <button type="button" class="boton-secundario"
                        onclick="alternarAjuste('cuerpoPerfil')">Cancelar</button>
            </div>
        </form>
    </div>
</div>

<%-- ===================== SECCION: CAMBIAR CONTRASEÑA ===================== --%>
<div class="ajuste-seccion" id="secContrasena">
    <div class="ajuste-cabecera" onclick="alternarAjuste('cuerpoContrasena')">
        <div class="ajuste-icono-titulo">
            <div class="ajuste-icono" style="background:#D4F5E9;color:#166534;">🔐</div>
            <div>
                <div class="ajuste-titulo">Cambiar contraseña</div>
                <div class="ajuste-subtitulo">Actualiza tu contraseña de acceso</div>
            </div>
        </div>
        <span class="ajuste-flecha">▼</span>
    </div>
    <div class="ajuste-cuerpo" id="cuerpoContrasena">
        <%-- POST -> AjustesServlet accion=contrasena --%>
        <form action="${pageContext.request.contextPath}/ajustes" method="POST">
            <input type="hidden" name="accion" value="contrasena"/>

            <div class="campo-grupo">
                <label class="campo-etiqueta">Contraseña actual</label>
                <div class="campo-con-icono">
                    <input type="password" name="contrasenaActual" class="campo-entrada"
                           placeholder="Tu contraseña actual" required autocomplete="current-password"/>
                    <button type="button" class="btn-ojo"
                            onclick="alternarContrasena('contrasenaActual',this)">👁</button>
                </div>
            </div>

            <div class="campo-grupo">
                <label class="campo-etiqueta">Nueva contraseña</label>
                <div class="campo-con-icono">
                    <input type="password" id="nuevaContrasena" name="nuevaContrasena"
                           class="campo-entrada" placeholder="Minimo 8 caracteres" required
                           oninput="validarContrasenaEnVivo(this.value)"
                           autocomplete="new-password"/>
                    <button type="button" class="btn-ojo"
                            onclick="alternarContrasena('nuevaContrasena',this)">👁</button>
                </div>
                <div class="requisitos-contrasena">
                    <span id="reqLongitud"  class="requisito">✗ Minimo 8 caracteres</span>
                    <span id="reqMayuscula" class="requisito">✗ Una mayuscula</span>
                    <span id="reqNumero"    class="requisito">✗ Un numero</span>
                </div>
            </div>

            <div class="campo-grupo">
                <label class="campo-etiqueta">Confirmar nueva contraseña</label>
                <div class="campo-con-icono">
                    <input type="password" id="confirmarContrasena" name="confirmarContrasena"
                           class="campo-entrada" placeholder="Repite la nueva contraseña" required
                           autocomplete="new-password"/>
                    <button type="button" class="btn-ojo"
                            onclick="alternarContrasena('confirmarContrasena',this)">👁</button>
                </div>
                <span id="mensajeCoincidencia" class="campo-ayuda"></span>
            </div>

            <p style="font-size:0.78rem;color:var(--gris-texto);margin-bottom:12px;">
                • Minimo 8 caracteres &nbsp;• Al menos una mayuscula y un numero
            </p>

            <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                <button type="submit" class="boton-primario">Guardar contraseña</button>
                <button type="button" class="boton-secundario"
                        onclick="alternarAjuste('cuerpoContrasena')">Cancelar</button>
            </div>
        </form>
    </div>
</div>

<%-- ===================== SECCION: RECORDATORIOS ===================== --%>
<div class="ajuste-seccion" id="secRecordatorios">
    <div class="ajuste-cabecera" onclick="alternarAjuste('cuerpoRecordatorios')">
        <div class="ajuste-icono-titulo">
            <div class="ajuste-icono" style="background:#FFF8E7;color:#B8860B;">🔔</div>
            <div>
                <div class="ajuste-titulo">Recordatorios</div>
                <div class="ajuste-subtitulo">Activar o desactivar notificaciones del ciclo</div>
            </div>
        </div>
        <span class="ajuste-flecha">▼</span>
    </div>
    <div class="ajuste-cuerpo" id="cuerpoRecordatorios">
        <%-- JSTL para iterar la lista de recordatorios --%>
        <c:choose>
            <c:when test="${empty recordatorios}">
                <p class="vacio-mensaje">No hay recordatorios configurados.</p>
            </c:when>
            <c:otherwise>
                <c:forEach var="rec" items="${recordatorios}">
                    <div class="recordatorio-fila">
                        <span><c:out value="${rec.obtenerEtiqueta()}"/></span>
                        <%--
                            Formulario POST por cada recordatorio para activar/desactivar.
                            El toggle envia el formulario automaticamente via JS.
                        --%>
                        <form action="${pageContext.request.contextPath}/ajustes"
                              method="POST" style="display:inline;" id="frmRec${rec.idRecordatorio}">
                            <input type="hidden" name="accion"          value="recordatorio"/>
                            <input type="hidden" name="idRecordatorio"  value="${rec.idRecordatorio}"/>
                            <input type="hidden" name="estado"
                                   id="estadoRec${rec.idRecordatorio}"
                                   value="${rec.activo ? 'inactivo' : 'activo'}"/>
                            <label class="toggle-label"
                                   title="${rec.activo ? 'Desactivar' : 'Activar'}">
                                <input type="checkbox"
                                       class="toggle-input"
                                       ${rec.activo ? 'checked' : ''}
                                       onchange="cambiarEstadoRecordatorio(${rec.idRecordatorio}, this.checked)"/>
                                <span class="toggle-slider"></span>
                            </label>
                        </form>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%-- ===================== SECCION: AYUDA / FAQ ===================== --%>
<div class="ajuste-seccion" id="secAyuda">
    <div class="ajuste-cabecera" onclick="alternarAjuste('cuerpoAyuda')">
        <div class="ajuste-icono-titulo">
            <div class="ajuste-icono" style="background:#EFF6FF;color:#1D4ED8;">❓</div>
            <div>
                <div class="ajuste-titulo">Ayuda</div>
                <div class="ajuste-subtitulo">Preguntas frecuentes sobre la aplicacion</div>
            </div>
        </div>
        <span class="ajuste-flecha">▼</span>
    </div>
    <div class="ajuste-cuerpo" id="cuerpoAyuda">
        <%-- Elementos estaticos de FAQ --%>
        <div class="faq-item">
            <h4 class="faq-pregunta">¿Como funciona el calculo del ciclo?</h4>
            <p class="faq-respuesta">
                Femy calcula las fases basandose en la fecha de inicio de tu ultimo periodo
                y la duracion promedio que hayas configurado. Las predicciones son aproximadas.
            </p>
        </div>
        <div class="faq-item">
            <h4 class="faq-pregunta">¿Mis datos son privados?</h4>
            <p class="faq-respuesta">
                Todos los datos se almacenan en la base de datos del servidor bajo cifrado.
                No compartimos informacion personal con terceros.
            </p>
        </div>
        <div class="faq-item">
            <h4 class="faq-pregunta">¿Como actualizo mis datos del ciclo?</h4>
            <p class="faq-respuesta">
                Ve al modulo Calendario y usa el formulario "Editar datos del ciclo"
                para ajustar la duracion y la fecha de inicio.
            </p>
        </div>
        <div class="faq-item">
            <h4 class="faq-pregunta">¿Que hago si mi ciclo es irregular?</h4>
            <p class="faq-respuesta">
                Puedes actualizar manualmente la fecha de inicio cada vez que comience tu periodo.
                Con el tiempo Femy calculara predicciones mas precisas.
            </p>
        </div>
    </div>
</div>

<%-- ===================== CERRAR SESION ===================== --%>
<div style="margin-top:24px;">
    <a href="${pageContext.request.contextPath}/cerrarSesion"
       class="boton-peligro boton-bloque"
       onclick="return confirm('¿Segura que deseas cerrar sesion?')">
        ↩ Cerrar sesion
    </a>
</div>

<%-- Expresion JSP: año en el pie --%>
<p class="pie-legal" style="margin-top:20px;">
    Femy &copy; <%= java.time.Year.now().getValue() %> &middot;
    <a href="#">Privacidad</a> &middot; <a href="#">Terminos</a>
</p>

<script>
/* JS especifico de ajustes: enviar formulario al cambiar toggle */
function cambiarEstadoRecordatorio(id, activo) {
    const campo = document.getElementById('estadoRec' + id);
    if (campo) campo.value = activo ? 'activo' : 'inactivo';
    document.getElementById('frmRec' + id)?.submit();
}
</script>

<%@ include file="/vistas/fragmentos/pie.jsp" %>
