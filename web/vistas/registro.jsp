<%--
    registro.jsp — Módulo de creación de cuenta.
    Elementos JSP: directivas, scriptlets, expresiones, EL, JSTL.
    Formulario HTML con método POST → RegistroServlet.doPost()
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.femy.util.Validaciones, java.time.LocalDate" %>

<%-- Scriptlet: calcular fechas límite para el input date --%>
<%
    String fechaMax = LocalDate.now().toString();
    String fechaMin = LocalDate.now().minusYears(120).toString();

    // Recuperar valores para repoblar el formulario tras un error
    String vCorreo   = request.getAttribute("correoIngresado")   != null ? (String)request.getAttribute("correoIngresado")   : "";
    String vNombre   = request.getAttribute("nombreIngresado")   != null ? (String)request.getAttribute("nombreIngresado")   : "";
    String vApellido = request.getAttribute("apellidoIngresado") != null ? (String)request.getAttribute("apellidoIngresado") : "";
    String vFecha    = request.getAttribute("fechaIngresada")    != null ? (String)request.getAttribute("fechaIngresada")    : "";
    String vSexo     = request.getAttribute("sexoIngresado")     != null ? (String)request.getAttribute("sexoIngresado")     : "F";
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Femy — Crear cuenta</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css"/>
</head>
<body class="pagina-auth">

<div class="registro-contenedor">

    <!-- Encabezado -->
    <div class="registro-header">
        <a href="${pageContext.request.contextPath}/bienvenida" class="btn-atras">← Volver</a>
        <div class="registro-header-titulo">
            <span class="logo-mini">🌸 Femy</span>
            <h1>Crear cuenta</h1>
        </div>
    </div>

    <%-- Alerta de error (JSTL c:if + EL) --%>
    <c:if test="${not empty mensajeError}">
        <div class="alerta alerta-error">✗ <c:out value="${mensajeError}"/></div>
    </c:if>

    <%-- =============================================
         FORMULARIO DE REGISTRO
         Método POST → RegistroServlet.doPost()
         ============================================= --%>
    <form action="${pageContext.request.contextPath}/registro"
          method="POST"
          id="formRegistro"
          novalidate>

        <!-- ======== SECCIÓN 1: DATOS DE CUENTA ======== -->
        <div class="seccion-form">
            <h3 class="seccion-form-titulo">
                <span class="paso-num paso-activo">1</span>
                Datos de acceso
            </h3>

            <div class="campo-grupo">
                <label for="correo" class="campo-etiqueta">
                    Correo electrónico <span class="req">*</span>
                </label>
                <%-- Expresión JSP para repoblar --%>
                <input type="email"
                       id="correo"
                       name="correo"
                       class="campo-entrada"
                       placeholder="tucorreo@ejemplo.com"
                       value="<%= Validaciones.escaparHtml(vCorreo) %>"
                       required
                       autocomplete="email"/>
                <span class="campo-ayuda">Este correo se usará para iniciar sesión</span>
            </div>

            <div class="campo-grupo">
                <label for="contrasena" class="campo-etiqueta">
                    Contraseña <span class="req">*</span>
                </label>
                <div class="campo-con-icono">
                    <input type="password"
                           id="contrasena"
                           name="contrasena"
                           class="campo-entrada"
                           placeholder="Mínimo 8 caracteres"
                           required
                           oninput="validarContrasenaVivo(this.value)"
                           autocomplete="new-password"/>
                    <button type="button" class="btn-ojo"
                            onclick="alternarContrasena('contrasena',this)">👁</button>
                </div>
                <!-- Indicadores de requisitos -->
                <div class="requisitos-wrap" id="requisitosContrasena">
                    <span id="reqLongitud"  class="req-item">✗ Mínimo 8 caracteres</span>
                    <span id="reqMayuscula" class="req-item">✗ Una mayúscula</span>
                    <span id="reqNumero"    class="req-item">✗ Un número</span>
                </div>
            </div>

            <div class="campo-grupo">
                <label for="confirmacion" class="campo-etiqueta">
                    Confirmar contraseña <span class="req">*</span>
                </label>
                <div class="campo-con-icono">
                    <input type="password"
                           id="confirmacion"
                           name="confirmacion"
                           class="campo-entrada"
                           placeholder="Repite la contraseña"
                           required
                           oninput="verificarCoincidencia()"
                           autocomplete="new-password"/>
                    <button type="button" class="btn-ojo"
                            onclick="alternarContrasena('confirmacion',this)">👁</button>
                </div>
                <span id="msgCoincidencia" class="campo-ayuda"></span>
            </div>
        </div>

        <!-- ======== SECCIÓN 2: DATOS PERSONALES ======== -->
        <div class="seccion-form">
            <h3 class="seccion-form-titulo">
                <span class="paso-num">2</span>
                Datos personales
            </h3>

            <div class="fila-campos">
                <div class="campo-grupo">
                    <label for="nombre" class="campo-etiqueta">
                        Nombre <span class="req">*</span>
                    </label>
                    <input type="text"
                           id="nombre"
                           name="nombre"
                           class="campo-entrada"
                           placeholder="Tu nombre"
                           value="<%= Validaciones.escaparHtml(vNombre) %>"
                           required
                           maxlength="50"/>
                </div>
                <div class="campo-grupo">
                    <label for="apellido" class="campo-etiqueta">
                        Apellido <span class="req">*</span>
                    </label>
                    <input type="text"
                           id="apellido"
                           name="apellido"
                           class="campo-entrada"
                           placeholder="Tu apellido"
                           value="<%= Validaciones.escaparHtml(vApellido) %>"
                           required
                           maxlength="50"/>
                </div>
            </div>

            <div class="campo-grupo">
                <label for="fechaNacimiento" class="campo-etiqueta">
                    Fecha de nacimiento
                </label>
                <%-- Expresión JSP: valores calculados en el scriptlet --%>
                <input type="date"
                       id="fechaNacimiento"
                       name="fechaNacimiento"
                       class="campo-entrada"
                       value="<%= Validaciones.escaparHtml(vFecha) %>"
                       max="<%= fechaMax %>"
                       min="<%= fechaMin %>"/>
            </div>

            <div class="campo-grupo">
                <label class="campo-etiqueta">Sexo biológico</label>
                <div class="radio-grupo">
                    <%-- Scriptlet: preseleccionar radio según valor guardado --%>
                    <label class="radio-opcion">
                        <input type="radio" name="sexo" value="F"
                               <%= "F".equals(vSexo) ? "checked" : "" %>/>
                        <span>♀ Femenino</span>
                    </label>
                    <label class="radio-opcion">
                        <input type="radio" name="sexo" value="M"
                               <%= "M".equals(vSexo) ? "checked" : "" %>/>
                        <span>♂ Masculino</span>
                    </label>
                    <label class="radio-opcion">
                        <input type="radio" name="sexo" value="O"
                               <%= "O".equals(vSexo) ? "checked" : "" %>/>
                        <span>⚧ Otro</span>
                    </label>
                </div>
            </div>
        </div>

        <!-- Términos -->
        <div class="campo-grupo">
            <label class="checkbox-opcion">
                <input type="checkbox" id="terminos" required/>
                <span>Acepto las <a href="#" class="enlace-texto">Políticas de privacidad</a>
                      y los <a href="#" class="enlace-texto">Términos de servicio</a></span>
            </label>
        </div>

        <button type="submit" class="boton-primario boton-bloque" id="btnRegistrar">
            Crear cuenta 🎉
        </button>
    </form>

    <div class="auth-separador"><span>¿Ya tienes cuenta?</span></div>
    <a href="${pageContext.request.contextPath}/bienvenida"
       class="boton-secundario boton-bloque">Iniciar sesión</a>

    <%-- Expresión JSP: año dinámico --%>
    <p class="pie-legal">Femy © <%= LocalDate.now().getYear() %> · Todos los derechos reservados</p>
</div>

<script src="${pageContext.request.contextPath}/js/femy.js"></script>
</body>
</html>
