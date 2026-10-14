<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="form-header">
  <h2>${empty e ? 'Registrar Nuevo Estudiante' : 'Actualizar Información de Estudiante'}</h2>
</div>

<form class="card-form" method="post" action="${ctx}/estudiantes">
  <input type="hidden" name="id" value="${e.id}">
  <div class="grid-form">
    <div class="form-group">
      <label>Carnet (6 dígitos numéricos) *</label>
      <input name="carnet" required value="<c:out value='${e.carnet}'/>" 
             maxlength="6" pattern="\d{6}" title="Debe ingresar exactamente 6 dígitos numéricos" 
             placeholder="Ej. 123456" oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 6);">
    </div>
    
    <div class="form-group">
      <label>Nombre Completo *</label>
      <input name="nombre" required value="<c:out value='${e.nombre}'/>" placeholder="Nombre completo del alumno">
    </div>
    
    <div class="form-group">
      <label>Carrera *</label>
      <input name="carrera" required value="<c:out value='${e.carrera}'/>" placeholder="Ej. Ingeniería en Software">
    </div>

    <!-- NUEVO CAMPO: Tipo de Carrera para las Horas Requeridas -->
    <div class="form-group">
      <label>Nivel de Carrera (Horas de Práctica) *</label>
      <select name="tipo_carrera" class="select-filter" required style="width: 100%; padding: 8px; border: 1px solid #ccc; border-radius: 4px;">
        <option value="">Seleccione el nivel...</option>
        <option value="TECNICO" ${e.tipo_carrera == 'TECNICO' ? 'selected' : ''}>Técnico (480 horas)</option>
        <option value="INGENIERIA" ${e.tipo_carrera == 'INGENIERIA' ? 'selected' : ''}>Ingeniería (650 horas)</option>
      </select>
    </div>
    
    <div class="form-group">
      <label>Correo Electrónico</label>
      <input type="email" name="correo" value="<c:out value='${e.correo}'/>" placeholder="correo@ejemplo.com">
    </div>
    
    <div class="form-group">
      <label>Teléfono (8 dígitos)</label>
      <input name="telefono" id="telefono" value="<c:out value='${e.telefono}'/>" 
             maxlength="9" placeholder="0000-0000" autocomplete="off"
             oninput="formatearTelefono(this);">
    </div>
  </div>
  
  <div class="form-actions">
    <button type="submit" class="btn">Guardar</button>
    <a class="btn gris" href="${ctx}/estudiantes">Cancelar</a>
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