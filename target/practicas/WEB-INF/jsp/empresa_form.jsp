<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="form-header">
  <h2>${empty e ? 'Registrar Nueva Empresa' : 'Actualizar Información de Empresa'}</h2>
</div>

<form class="card-form" method="post" action="${ctx}/empresas">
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
    <div class="form-group" style="grid-column: 1 / -1;">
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

<jsp:include page="_footer.jsp"/>