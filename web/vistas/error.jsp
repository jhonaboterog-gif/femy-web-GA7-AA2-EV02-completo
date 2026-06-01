<%--
    error.jsp - Pagina de error personalizada (404 y 500).
    Proyecto Femy - GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andres Garcia Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Femy - Error</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css"/>
</head>
<body class="body-auth">
<div style="text-align:center;max-width:440px;">
    <div style="font-size:4rem;margin-bottom:16px;">🌸</div>
    <h1 style="font-family:'Playfair Display',serif;font-size:2rem;color:var(--lila-fuerte);margin-bottom:8px;">
        <%-- Expresion JSP: codigo de error --%>
        Ups... algo salio mal
    </h1>
    <p style="color:var(--gris-texto);margin-bottom:28px;font-size:0.95rem;line-height:1.6;">
        La pagina que buscas no existe o ocurrio un error inesperado.<br/>
        Vuelve al inicio y continua con tu seguimiento.
    </p>
    <a href="${pageContext.request.contextPath}/bienvenida"
       class="boton-primario">
        Volver al inicio
    </a>
    <p class="pie-legal" style="margin-top:24px;">
        Femy &copy; <%= java.time.Year.now().getValue() %>
    </p>
</div>
</body>
</html>
