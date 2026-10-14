<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="bar">
  <h2>Gestión de Estudiantes</h2>
  <a class="btn primary" href="${ctx}/estudiantes?accion=nuevo">+ Nuevo Estudiante</a>
</div>

<!-- ========================================== -->
<!-- PESTAÑAS DE ACTIVOS E INACTIVOS            -->
<!-- ========================================== -->
<div class="tabs-container" style="margin-bottom: 20px; display: flex; gap: 10px; border-bottom: 2px solid #e9ecef; padding-bottom: 10px;">
  <a href="${ctx}/estudiantes?tab=activos&q=${q}" class="btn ${empty param.tab || param.tab == 'activos' ? 'primary' : 'secondary'}">Activos</a>
  <a href="${ctx}/estudiantes?tab=inactivos&q=${q}" class="btn ${param.tab == 'inactivos' ? 'primary' : 'secondary'}">Inactivos / Eliminados</a>
</div>

<form class="search-bar" method="get" action="${ctx}/estudiantes">
  <!-- Mantener la pestaña activa al realizar búsquedas -->
  <input type="hidden" name="tab" value="${param.tab != null ? param.tab : 'activos'}">
  <input name="q" id="searchInput" value="<c:out value='${q}'/>" placeholder="Buscar por nombre o carnet" autocomplete="off">
  <button type="submit" class="btn secondary">Buscar</button>
</form>

<div class="table-responsive">
  <table class="styled-table" id="estudiantesTable">
    <thead>
      <tr>
        <th>Carnet</th>
        <th>Nombre</th>
        <th>Carrera</th>
        <th>Correo</th>
        <th>Teléfono</th>
        <th>Acciones</th>
      </tr>
    </thead>
    <tbody>
      <c:forEach var="e" items="${lista}">
        <tr>
          <td><span class="link-bold"><c:out value="${e.carnet}"/></span></td>
          <td><c:out value="${e.nombre}"/></td>
          <td><c:out value="${e.carrera}"/></td>
          <td><c:out value="${e.correo}"/></td>
          <td><c:out value="${e.telefono}"/></td>
          <td class="acc">
            <c:choose>
              <%-- Pestaña Activos --%>
              <c:when test="${empty param.tab || param.tab == 'activos'}">
                <a href="${ctx}/estudiantes?accion=editar&id=${e.id}" class="btn-action edit">Editar</a>
                <button type="button" class="btn-action delete" onclick="abrirModalAccion('eliminar', '${ctx}/estudiantes?accion=eliminar&id=${e.id}&tab=activos')">Eliminar</button>
              </c:when>
              <%-- Pestaña Inactivos --%>
              <c:otherwise>
                <button type="button" class="btn-action edit" style="background-color: #28a745; color: white; border: none; cursor: pointer;" onclick="abrirModalAccion('restaurar', '${ctx}/estudiantes?accion=restaurar&id=${e.id}&tab=inactivos')">Restaurar</button>
              </c:otherwise>
            </c:choose>
          </td>
        </tr>
      </c:forEach>
      <c:if test="${empty lista}">
        <tr><td colspan="6" class="text-center">No se encontraron estudiantes registrados en esta sección.</td></tr>
      </c:if>
    </tbody>
  </table>
</div>

<!-- ========================================== -->
<!-- MODAL DE CONFIRMACIÓN DINÁMICO           -->
<!-- ========================================== -->
<div id="modalAccion" class="custom-modal-overlay" style="display: none;">
  <div class="custom-modal-card">
    <div class="modal-header">
      <h3 id="modalTitulo">Título</h3>
    </div>
    <div class="modal-body">
      <p id="modalMensaje">Mensaje de confirmación.</p>
    </div>
    <div class="modal-footer">
      <button type="button" class="btn secondary" onclick="cerrarModalAccion()">Cancelar</button>
      <a id="btnConfirmarAccion" href="#" class="btn">Sí, confirmar</a>
    </div>
  </div>
</div>

<!-- Estilos rápidos para el Modal y pestañas -->
<style>
.custom-modal-overlay {
  position: fixed;
  top: 0; left: 0; width: 100%; height: 100%;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
  animation: fadeIn 0.2s ease-in-out;
}
.custom-modal-card {
  background: #fff;
  padding: 24px;
  border-radius: 12px;
  width: 100%;
  max-width: 400px;
  box-shadow: 0 10px 25px rgba(0,0,0,0.2);
  text-align: left;
}
.modal-header h3 { margin-top: 0; color: #333; font-size: 1.25rem; }
.modal-body p { color: #666; font-size: 0.95rem; line-height: 1.5; }
.modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 20px;
}
.btn.danger {
  background-color: #dc3545;
  color: white;
  border: none;
  padding: 8px 16px;
  border-radius: 6px;
  cursor: pointer;
  text-decoration: none;
  display: inline-block;
  font-size: 0.9rem;
}
.btn.danger:hover { background-color: #bb2d3b; }

.btn.success {
  background-color: #28a745;
  color: white;
  border: none;
  padding: 8px 16px;
  border-radius: 6px;
  cursor: pointer;
  text-decoration: none;
  display: inline-block;
  font-size: 0.9rem;
}
.btn.success:hover { background-color: #218838; }

@keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
</style>

<script>
// Filtrado instantáneo en tiempo real mientras el usuario escribe
document.getElementById('searchInput').addEventListener('input', function() {
    let filter = this.value.toLowerCase().trim();
    let rows = document.querySelectorAll('#estudiantesTable tbody tr');

    rows.forEach(row => {
        if (row.cells.length === 1) return;

        let carnet = row.cells[0] ? row.cells[0].textContent.toLowerCase() : '';
        let nombre = row.cells[1] ? row.cells[1].textContent.toLowerCase() : '';
        let carrera = row.cells[2] ? row.cells[2].textContent.toLowerCase() : '';

        if (carnet.includes(filter) || nombre.includes(filter) || carrera.includes(filter)) {
            row.style.display = '';
        } else {
            row.style.display = 'none';
        }
    });
});

// Funciones para controlar el modal dinámico
function abrirModalAccion(tipo, urlAccion) {
    const modal = document.getElementById('modalAccion');
    const titulo = document.getElementById('modalTitulo');
    const mensaje = document.getElementById('modalMensaje');
    const btnConfirmar = document.getElementById('btnConfirmarAccion');
    
    btnConfirmar.href = urlAccion;
    
    if (tipo === 'eliminar') {
        titulo.textContent = '¿Desactivar estudiante?';
        mensaje.textContent = 'Estás a punto de desactivar este estudiante de forma lógica. Pasará al historial de inactivos.';
        btnConfirmar.className = 'btn danger';
        btnConfirmar.textContent = 'Sí, eliminar';
    } else if (tipo === 'restaurar') {
        titulo.textContent = '¿Restaurar estudiante?';
        mensaje.textContent = 'Estás a punto de reactivar este estudiante. Volverá a aparecer en la sección de activos.';
        btnConfirmar.className = 'btn success';
        btnConfirmar.textContent = 'Sí, restaurar';
    }
    
    modal.style.display = 'flex';
}

function cerrarModalAccion() {
    const modal = document.getElementById('modalAccion');
    modal.style.display = 'none';
}

window.onclick = function(event) {
    const modal = document.getElementById('modalAccion');
    if (event.target == modal) {
        cerrarModalAccion();
    }
}
</script>

<jsp:include page="_footer.jsp"/>