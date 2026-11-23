<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="module-page">
  <header class="page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-user-graduate" aria-hidden="true"></i> Comunidad estudiantil</span>
      <h1>Gestión de estudiantes</h1>
      <p>Administra perfiles y consulta la información académica de los participantes.</p>
    </div>
    <div class="page-hero-side">
      <a class="btn page-hero-button" href="${ctx}/estudiantes?accion=nuevo"><i class="fa-solid fa-plus" aria-hidden="true"></i> Nuevo estudiante</a>
      <div class="page-hero-art" aria-hidden="true">
        <i class="fa-solid fa-user-graduate"></i>
        <i class="fa-solid fa-id-card"></i>
      </div>
    </div>
  </header>

<!-- ========================================== -->
<!-- PESTAÑAS DE ACTIVOS E INACTIVOS            -->
<!-- ========================================== -->
<div class="tabs-container">
  <a href="${ctx}/estudiantes?tab=activos&q=${q}" class="module-tab ${empty param.tab || param.tab == 'activos' ? 'on' : ''}"><i class="fa-solid fa-user-check" aria-hidden="true"></i> Activos</a>
  <a href="${ctx}/estudiantes?tab=inactivos&q=${q}" class="module-tab ${param.tab == 'inactivos' ? 'on' : ''}"><i class="fa-solid fa-box-archive" aria-hidden="true"></i> Inactivos / eliminados</a>
</div>

<form class="list-toolbar" method="get" action="${ctx}/estudiantes">
  <!-- Mantener la pestaña activa al realizar búsquedas -->
  <input type="hidden" name="tab" value="${param.tab != null ? param.tab : 'activos'}">
  <div class="toolbar-heading">
    <span class="toolbar-icon"><i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i></span>
    <div><strong>Buscar estudiantes</strong><small>Por nombre o carnet</small></div>
  </div>
  <div class="toolbar-search">
    <i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i>
    <input name="q" id="searchInput" value="<c:out value='${q}'/>" placeholder="Escribe un nombre o carnet" autocomplete="off">
  </div>
  <button type="submit" class="btn toolbar-submit">Buscar</button>
</form>

<section class="data-panel">
  <div class="data-panel-heading">
    <div>
      <h2>${param.tab == 'inactivos' ? 'Historial de estudiantes' : 'Listado de estudiantes'}</h2>
      <p>Información de contacto y nivel académico.</p>
    </div>
    <span class="data-panel-icon"><i class="fa-solid fa-address-book" aria-hidden="true"></i></span>
  </div>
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
                <button type="button" class="btn-action restore" onclick="abrirModalAccion('restaurar', '${ctx}/estudiantes?accion=restaurar&id=${e.id}&tab=inactivos')">Restaurar</button>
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
</section>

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

<script>
// Filtrado instantáneo en tiempo real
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

if (window.__estudiantesModalHandler) {
  window.removeEventListener('click', window.__estudiantesModalHandler);
}
window.__estudiantesModalHandler = function (event) {
  const modal = document.getElementById('modalAccion');
  if (modal && event.target === modal) {
    cerrarModalAccion();
  }
};
window.addEventListener('click', window.__estudiantesModalHandler);

function abrirModalAccion(tipo, urlAccion) {
    const modal = document.getElementById('modalAccion');
    const titulo = document.getElementById('modalTitulo');
    const mensaje = document.getElementById('modalMensaje');
    const btnConfirmar = document.getElementById('btnConfirmarAccion');
    if (!modal) return;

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
    if (modal) modal.style.display = 'none';
}
</script>

</div>
<jsp:include page="_footer.jsp"/>