<%-- index.jsp — Redirige al servlet de bienvenida --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<% response.sendRedirect(request.getContextPath() + "/bienvenida"); %>
