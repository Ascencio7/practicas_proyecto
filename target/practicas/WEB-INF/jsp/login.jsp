<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Prácticas ITCA-FEPADE | Iniciar sesión</title>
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
      <h1>Prácticas<br>ITCA-FEPADE</h1>
      <p>Acceso administrativo para gestionar prácticas profesionales, estudiantes, empresas y reportes institucionales.</p>
    </div>
    <div class="login-brand-decoration" aria-hidden="true">
      <i class="fa-solid fa-briefcase"></i>
      <span></span>
    </div>
    <p class="login-brand-footer">Formación que conecta con tu futuro.</p>
  </section>

  <section class="login-form-panel">
    <div class="login-card">
      <span class="login-welcome-icon"><i class="fa-solid fa-hand-wave" aria-hidden="true"></i></span>
      <p class="login-kicker">Acceso restringido</p>
      <h2>Inicio de sesión administrativo</h2>
      <p class="login-intro">Ingresa tus credenciales de administrador para acceder al sistema.</p>

      <c:if test="${not empty error}">
        <div class="alert-error"><c:out value="${error}"/></div>
      </c:if>

      <form method="post" action="${ctx}/login" class="login-form">
        <div class="form-group">
          <label for="usuario">Usuario</label>
          <div class="login-input-wrap">
            <i class="fa-regular fa-user" aria-hidden="true"></i>
            <input id="usuario" name="usuario" required autofocus
                   autocomplete="username" placeholder="Ingresa tu usuario">
          </div>
        </div>
        <div class="form-group">
          <label for="clave">Contraseña</label>
          <div class="password-input-wrap login-input-wrap">
            <i class="fa-solid fa-lock login-input-icon" aria-hidden="true"></i>
            <input id="clave" type="password" name="clave" required
                   autocomplete="current-password" placeholder="Ingresa tu contraseña">
            <button type="button" class="password-toggle" data-toggle-password
                    aria-label="Mostrar contraseña" aria-pressed="false" aria-controls="clave"
                    data-password-label="contraseña">
              <i class="fa-solid fa-eye" aria-hidden="true"></i>
            </button>
          </div>
        </div>
        <button type="submit" class="btn-submit">
          Iniciar sesión <i class="fa-solid fa-arrow-right" aria-hidden="true"></i>
        </button>
        <p class="login-security">
  ¿No tienes cuenta? <a href="${ctx}/registro-sesion">Crear una cuenta</a>
</p>
      </form>
      <p class="login-security"><i class="fa-solid fa-shield-halved" aria-hidden="true"></i> Sistema exclusivo para administradores autorizados</p>
    </div>
    <p class="login-copyright">&copy; 2026 ITCA-FEPADE · Acceso administrativo</p>
  </section>
</main>

<script>
document.querySelectorAll('[data-toggle-password]').forEach(button => {
  button.addEventListener('mousedown', event => event.preventDefault());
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