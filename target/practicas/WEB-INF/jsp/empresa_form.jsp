<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="module-page">
  <header class="page-hero form-page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-handshake" aria-hidden="true"></i> Red de colaboración</span>
      <h1>${empty e ? 'Nueva empresa' : 'Editar empresa'}</h1>
      <p>Registra la institución y los datos de las personas de contacto.</p>
    </div>
    <div class="page-hero-art" aria-hidden="true">
      <i class="fa-solid fa-building"></i>
      <i class="fa-solid fa-address-card"></i>
    </div>
  </header>

<form class="card-form module-form-card" method="post" action="${ctx}/empresas">
  <div class="form-card-heading">
    <span class="toolbar-icon"><i class="fa-solid fa-building" aria-hidden="true"></i></span>
    <div><h2>Datos de la empresa</h2><p>Los campos marcados con * son obligatorios.</p></div>
  </div>
  <input type="hidden" name="id" value="${e.id}">
  <div class="grid-form">
    <div class="form-group">
      <label>Nombre de la Empresa *</label>
      <input name="nombre" required value="<c:out value='${e.nombre}'/>" placeholder="Ej. Institución o Empresa S.A. de C.V.">
    </div>
    <div class="form-group">
      <label>Persona de Contacto</label>
      <input name="contacto" value="<c:out value='${e.contacto}'/>" placeholder="Nombre del supervisor o encargado">
    </div>
    <div class="form-group">
      <label>Correo Electrónico</label>
      <input type="email" name="correo" value="<c:out value='${e.correo}'/>" placeholder="correo@empresa.com">
    </div>
    <div class="form-group">
      <label>Teléfono (8 dígitos)</label>
      <input name="telefono" id="telefono" value="<c:out value='${e.telefono}'/>" 
             maxlength="9" placeholder="0000-0000" autocomplete="off"
             oninput="formatearTelefono(this);">
    </div>
    <div class="form-group form-group-wide">
      <label>Dirección</label>
      <input name="direccion" value="<c:out value='${e.direccion}'/>" placeholder="Ubicación física de la empresa">
    </div>
  </div>
  
  <div class="form-actions">
    <button type="submit" class="btn">Guardar</button>
    <a class="btn gris" href="${ctx}/empresas">Cancelar</a>
  </div>
</form>

<script>
function formatearTelefono(input) {
    let valor = input.value.replace(/\D/g, '');
    if (valor.length > 8) {
        valor = valor.slice(0, 8);
    }
    if (valor.length > 4) {
        input.value = valor.slice(0, 4) + '-' + valor.slice(4);
    } else {
        input.value = valor;
    }
}
</script>

</div>
<jsp:include page="_footer.jsp"/>