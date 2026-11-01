<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="_header.jsp"/>

<div class="module-page">
  <header class="page-hero form-page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-user-shield" aria-hidden="true"></i> Cuenta personal</span>
      <h1>Mi perfil</h1>
      <p>Actualiza tu nombre y usuario. Si lo necesitas, también puedes cambiar tu contraseña.</p>
    </div>
    <div class="page-hero-art" aria-hidden="true">
      <i class="fa-solid fa-user"></i>
      <i class="fa-solid fa-shield-halved"></i>
    </div>
  </header>

  <c:if test="${not empty error}">
    <div class="alert-error"><c:out value="${error}"/></div>
  </c:if>

  <form class="card-form module-form-card profile-form" method="post" action="${ctx}/perfil">
    <div class="form-card-heading">
      <span class="toolbar-icon"><i class="fa-solid fa-address-card" aria-hidden="true"></i></span>
      <div><h2>Datos de la cuenta</h2><p>Tu cuenta no se puede eliminar desde esta pantalla.</p></div>
    </div>

    <div class="grid-form">
      <div class="form-group">
        <label for="nombre">Nombre completo *</label>
        <input id="nombre" name="nombre" maxlength="100" required
               value="<c:out value='${perfil.nombre}'/>" autocomplete="name">
      </div>
      <div class="form-group">
        <label for="usuario">Nombre de usuario *</label>
        <input id="usuario" name="usuario" maxlength="40" required
               value="<c:out value='${perfil.usuario}'/>" autocomplete="username">
      </div>
    </div>

    <div class="profile-password-heading">
      <span class="toolbar-icon"><i class="fa-solid fa-lock" aria-hidden="true"></i></span>
      <div><h2>Cambiar contraseña</h2><p>Deja estos campos vacíos si no deseas cambiarla.</p></div>
    </div>

    <div class="grid-form">
      <div class="form-group">
        <label for="clave_actual">Contraseña actual</label>
        <div class="password-input-wrap">
          <input id="clave_actual" type="password" name="clave_actual"
                 autocomplete="current-password">
          <button type="button" class="password-toggle" data-toggle-password
                  aria-label="Mostrar contraseña actual" aria-pressed="false"
                  aria-controls="clave_actual" data-password-label="contraseña actual">
            <i class="fa-solid fa-eye" aria-hidden="true"></i>
          </button>
        </div>
      </div>
      <div class="form-group">
        <label for="clave_nueva">Nueva contraseña</label>
        <div class="password-input-wrap">
          <input id="clave_nueva" type="password" name="clave_nueva"
                 minlength="8" autocomplete="new-password">
          <button type="button" class="password-toggle" data-toggle-password
                  aria-label="Mostrar nueva contraseña" aria-pressed="false"
                  aria-controls="clave_nueva" data-password-label="nueva contraseña">
            <i class="fa-solid fa-eye" aria-hidden="true"></i>
          </button>
        </div>
      </div>
      <div class="form-group">
        <label for="confirmar_clave">Confirmar nueva contraseña</label>
        <div class="password-input-wrap">
          <input id="confirmar_clave" type="password" name="confirmar_clave"
                 minlength="8" autocomplete="new-password">
          <button type="button" class="password-toggle" data-toggle-password
                  aria-label="Mostrar confirmación de contraseña" aria-pressed="false"
                  aria-controls="confirmar_clave" data-password-label="confirmación de contraseña">
            <i class="fa-solid fa-eye" aria-hidden="true"></i>
          </button>
        </div>
      </div>
    </div>

    <div class="form-actions">
      <button type="submit" class="btn profile-save"><i class="fa-solid fa-check" aria-hidden="true"></i> Guardar cambios</button>
      <a class="btn gris" href="${ctx}/dashboard">Cancelar</a>
    </div>
  </form>
</div>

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

<jsp:include page="_footer.jsp"/>
