<%--
    recuperar.jsp — Recuperación de contraseña.
    GET  → muestra formulario
    POST → RecuperarServlet procesa el correo
    Proyecto Femy — GA7-220501096-AA2-EV02
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Femy — Recuperar contraseña</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css"/>
</head>
<body class="pagina-auth">
<div class="auth-contenedor auth-contenedor-simple">
    <div class="auth-panel-der" style="max-width:480px;margin:auto;">

        <div class="registro-header">
            <a href="${pageContext.request.contextPath}/bienvenida" class="btn-atras">← Volver</a>
        </div>

        <c:if test="${not empty mensajeExito}">
            <div class="alerta alerta-exito">✓ <c:out value="${mensajeExito}"/></div>
        </c:if>
        <c:if test="${not empty mensajeError}">
            <div class="alerta alerta-error">✗ <c:out value="${mensajeError}"/></div>
        </c:if>

        <div class="auth-form-encabezado">
            <div style="font-size:3rem;text-align:center;">🔐</div>
            <h2>Recuperar contraseña</h2>
            <p>Ingresa tu correo y te enviaremos instrucciones para restablecer tu contraseña.</p>
        </div>

        <form action="${pageContext.request.contextPath}/recuperar"
              method="POST">
            <div class="campo-grupo">
                <label for="correo" class="campo-etiqueta">Correo electrónico</label>
                <input type="email" id="correo" name="correo"
                       class="campo-entrada" placeholder="tu@correo.com" required/>
            </div>
            <button type="submit" class="boton-primario boton-bloque">
                Enviar enlace de recuperación
            </button>
        </form>

        <p class="pie-legal" style="margin-top:20px;">
            <a href="${pageContext.request.contextPath}/bienvenida" class="enlace-texto">
                Volver a iniciar sesión
            </a>
        </p>
    </div>
</div>
</body>
</html>
