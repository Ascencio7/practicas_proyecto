<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="currentPath" value="${requestScope['jakarta.servlet.forward.servlet_path']}"/>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sistema de Seguimiento de Practicas Profesionales</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link rel="stylesheet" href="${ctx}/css/style.css?v=<%= System.currentTimeMillis() %>">
</head>
<body>
<nav class="navbar">
    <div class="logo">Sistema de Prácticas</div>
    <c:if test="${not empty sessionScope.usuario}">
        <div class="nav-links">
            <a href="${ctx}/dashboard" class="${currentPath == '/dashboard' ? 'on' : ''}">Inicio</a>
            <a href="${ctx}/practicas" class="${currentPath == '/practicas' || currentPath == '/registros' ? 'on' : ''}">Prácticas</a>
            <a href="${ctx}/estudiantes" class="${currentPath == '/estudiantes' ? 'on' : ''}">Estudiantes</a>
            <a href="${ctx}/empresas" class="${currentPath == '/empresas' ? 'on' : ''}">Empresas</a>
            <a href="${ctx}/reportes" class="${currentPath == '/reportes' ? 'on' : ''}">Reportes</a>
        </div>
        <div class="nav-user">
            <a href="${ctx}/perfil" class="nav-profile ${currentPath == '/perfil' ? 'on' : ''}">
                <i class="fa-solid fa-circle-user" aria-hidden="true"></i>
                <span>Mi perfil</span>
            </a>
            <a href="${ctx}/login?accion=salir" class="btn-salir">Cerrar sesión</a>
        </div>
    </c:if>
</nav>
<main class="container">

<!-- Alertas y limpieza limpia y segura con JSTL -->
<c:if test="${not empty sessionScope.msg}">
    <div class="alert"><c:out value="${sessionScope.msg}"/></div>
    <c:remove var="msg" scope="session"/>
</c:if>

<c:if test="${not empty sessionScope.mensaje}">
    <div class="alert"><c:out value="${sessionScope.mensaje}"/></div>
    <c:remove var="mensaje" scope="session"/>
</c:if>

<c:if test="${not empty sessionScope.flash}">
    <div class="alert"><c:out value="${sessionScope.flash}"/></div>
    <c:remove var="flash" scope="session"/>
</c:if>