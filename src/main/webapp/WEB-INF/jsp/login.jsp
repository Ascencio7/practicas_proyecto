<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Acceso al Sistema - Seguimiento de Prácticas Profesionales</title>
    <link rel="stylesheet" href="${ctx}/css/style.css">
</head>
<body style="background: #0f172a; display: flex; align-items: center; justify-content: center; min-height: 100vh; margin: 0;">

<div class="login-wrapper" style="width: 100%; max-width: 380px; padding: 16px;">
  <div class="login-card">
    <div class="brand-icon">🔒</div>
    <h2>Acceso al Sistema</h2>
    <p class="sub">Sistema de Seguimiento de Prácticas Profesionales</p>
    
    <c:if test="${not empty error}">
      <div class="alert-error"><c:out value="${error}"/></div>
    </c:if>
    
    <form method="post" action="${ctx}/login" class="login-form">
      <div class="form-group" style="text-align: left;">
        <label>Usuario</label>
        <input name="usuario" required autofocus placeholder="Ingrese su usuario">
      </div>
      <div class="form-group" style="text-align: left;">
        <label>Contraseña</label>
        <input type="password" name="clave" required placeholder="••••••••">
      </div>
      <button type="submit" class="btn-submit">Iniciar Sesión</button>
    </form>
  </div>
</div>

</body>
</html>