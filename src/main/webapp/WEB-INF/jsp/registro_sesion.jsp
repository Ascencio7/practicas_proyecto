<%-- 
    Document   : registro_sesion
    Created on : 2 nov 2026, 11:20:10 a. m.
    Author     : Emir Alvarado
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Prácticas ITCA-FEPADE | Crear cuenta</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link rel="stylesheet" href="${ctx}/css/style.css?v=<%= System.currentTimeMillis() %>">
</head>
<body class="login-page">
<main class="login-layout">
  <section class="login-brand-panel" aria-label="Prácticas ITCA-FEPADE">
    <div class="login-brand">
      <span class="login-brand-mark"><i class="fa-solid fa-graduation-cap" aria-hidden="true"></i></span>
      <span>ITCA <b>FEPADE</b></span>
    </div>
    <div class="login-brand-copy">
      <span class="login-eyebrow">Plataforma institucional</span>
      <h1>Crear<br>cuenta</h1>
      <p>Regístrate para gestionar prácticas profesionales, estudiantes, empresas y reportes.</p>
    </div>
    <p class="login-brand-footer">Formación que conecta con tu futuro.</p>
  </section>

  <section class="login-form-panel">
    <div class="login-card">
      <p class="login-kicker">Registro abierto</p>
      <h2>Crear nueva cuenta</h2>
      <p class="login-intro">Completa los datos para acceder al sistema.</p>

      <c:if test="${not empty error}">
        <div class="alert-error"><c:out value="${error}"/></div>
      </c:if>

      <form method="post" action="${ctx}/registro-sesion" class="login-form">
        <div class="form-group">
          <label for="nombre">Nombre completo</label>
          <div class="login-input-wrap">
            <i class="fa-regular fa-id-card" aria-hidden="true"></i>
            <input id="nombre" name="nombre" required maxlength="100"
                   value="<c:out value='${nombre}'/>" autocomplete="name">
          </div>
        </div>
        <div class="form-group">
          <label for="usuario">Usuario</label>
          <div class="login-input-wrap">
            <i class="fa-regular fa-user" aria-hidden="true"></i>
            <input id="usuario" name="usuario" required maxlength="40"
                   value="<c:out value='${usuario}'/>" autocomplete="username"
                   pattern="[A-Za-z0-9._-]{3,40}">
          </div>
        </div>
        <div class="form-group">
          <label for="clave">Contraseña</label>
          <div class="password-input-wrap login-input-wrap">
            <i class="fa-solid fa-lock login-input-icon" aria-hidden="true"></i>
            <input id="clave" type="password" name="clave" required minlength="8"
                   autocomplete="new-password">
            <button type="button" class="password-toggle" data-toggle-password
                    aria-label="Mostrar contraseña" aria-pressed="false"
                    aria-controls="clave" data-password-label="contraseña">
              <i class="fa-solid fa-eye" aria-hidden="true"></i>
            </button>
          </div>
        </div>
        <div class="form-group">
          <label for="confirmar_clave">Confirmar contraseña</label>
          <div class="password-input-wrap login-input-wrap">
            <i class="fa-solid fa-lock login-input-icon" aria-hidden="true"></i>
            <input id="confirmar_clave" type="password" name="confirmar_clave" required minlength="8"
                   autocomplete="new-password">
            <button type="button" class="password-toggle" data-toggle-password
                    aria-label="Mostrar confirmación" aria-pressed="false"
                    aria-controls="confirmar_clave" data-password-label="confirmación">
              <i class="fa-solid fa-eye" aria-hidden="true"></i>
            </button>
          </div>
        </div>
        <button type="submit" class="btn-submit">
          Crear cuenta <i class="fa-solid fa-arrow-right" aria-hidden="true"></i>
        </button>
      </form>
      <p class="login-security">
        ¿Ya tienes cuenta? <a href="${ctx}/login">Inicia sesión</a>
      </p>
    </div>
    <p class="login-copyright">&copy; 2026 ITCA-FEPADE</p>
  </section>
</main>

<script>
document.querySelectorAll('[data-toggle-password]').forEach(button => {
  button.addEventListener('mousedown', e => e.preventDefault());
  button.addEventListener('click', () => {
    const input = document.getElementById(button.getAttribute('aria-controls'));
    const visible = input.type === 'password';
    input.type = visible ? 'text' : 'password';
    button.setAttribute('aria-pressed', String(visible));
    button.setAttribute('aria-label',
      `${visible ? 'Ocultar' : 'Mostrar'} ${button.dataset.passwordLabel}`);
    button.title = button.getAttribute('aria-label');
    button.querySelector('i').className = `fa-solid ${visible ? 'fa-eye-slash' : 'fa-eye'}`;
  });
});
</script>
</body>
</html>