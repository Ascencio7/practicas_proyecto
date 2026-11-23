<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="module-page">
  <header class="page-hero form-page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-user-graduate" aria-hidden="true"></i> Comunidad estudiantil</span>
      <h1>${empty e ? 'Nuevo estudiante' : 'Editar estudiante'}</h1>
      <p>Completa la información académica y de contacto del estudiante.</p>
    </div>
    <div class="page-hero-art" aria-hidden="true">
      <i class="fa-solid fa-user-plus"></i>
      <i class="fa-solid fa-id-card"></i>
    </div>
  </header>

<form class="card-form module-form-card" method="post" action="${ctx}/estudiantes">
  <div class="form-card-heading">
    <span class="toolbar-icon"><i class="fa-solid fa-address-card" aria-hidden="true"></i></span>
    <div><h2>Datos del estudiante</h2><p>Los campos marcados con * son obligatorios.</p></div>
  </div>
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
      <select name="tipo_carrera" class="select-filter" required>
<<<<<<< HEAD
    <option value="">Seleccione el nivel...</option>
    <option value="TECNICO" <c:if test="${e.tipo_carrera == 'TECNICO'}">selected</c:if>>Técnico (480 horas)</option>
    <option value="INGENIERIA" <c:if test="${e.tipo_carrera == 'INGENIERIA'}">selected</c:if>>Ingeniería (650 horas)</option>
</select>
=======
        <option value="">Seleccione el nivel...</option>
        <option value="TECNICO" ${e.tipo_carrera == 'TECNICO' ? 'selected' : ''}>Técnico (480 horas)</option>
        <option value="INGENIERIA" ${e.tipo_carrera == 'INGENIERIA' ? 'selected' : ''}>Ingeniería (650 horas)</option>
      </select>
>>>>>>> b31b426 (Cambios)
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
    // Guardar la posición actual del cursor
    let cursorPos = input.selectionStart;
    let originalLength = input.value.length;
    
    // Quitar todo lo que no sea número
    let valor = input.value.replace(/\D/g, '');
    
    // Limitar a 8 números máximo
    if (valor.length > 8) {
        valor = valor.slice(0, 8);
    }
    
    // Dar formato con el guion
    let formateado = valor;
    if (valor.length > 4) {
        formateado = valor.slice(0, 4) + '-' + valor.slice(4);
    }
    
    // Asignar el valor de vuelta
    input.value = formateado;
    
    // Ajustar la posición del cursor para que no salte al final
    if (cursorPos < originalLength || input.value.length === originalLength) {
        // Si el usuario está borrando, mover el cursor un paso atrás
        input.setSelectionRange(cursorPos, cursorPos);
    }
}
</script>

</div>
<jsp:include page="_footer.jsp"/>