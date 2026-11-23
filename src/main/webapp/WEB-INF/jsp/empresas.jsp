<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="module-page">
  <header class="page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-handshake" aria-hidden="true"></i> Red de colaboración</span>
      <h1>Gestión de empresas</h1>
      <p>Organiza las instituciones colaboradoras y mantén actualizados sus contactos.</p>
    </div>
    <div class="page-hero-side">
      <a class="btn page-hero-button" href="${ctx}/empresas?accion=nuevo"><i class="fa-solid fa-plus" aria-hidden="true"></i> Nueva empresa</a>
      <div class="page-hero-art" aria-hidden="true">
        <i class="fa-solid fa-building"></i>
        <i class="fa-solid fa-handshake"></i>
      </div>
    </div>
  </header>

<!-- ========================================== -->
<!-- PESTAÑAS DE ACTIVOS E INACTIVOS            -->
<!-- ========================================== -->
<div class="tabs-container">
  <a href="${ctx}/empresas?tab=activos&q=${q}" class="module-tab ${empty param.tab || param.tab == 'activos' ? 'on' : ''}"><i class="fa-solid fa-building-circle-check" aria-hidden="true"></i> Activas</a>
  <a href="${ctx}/empresas?tab=inactivos&q=${q}" class="module-tab ${param.tab == 'inactivos' ? 'on' : ''}"><i class="fa-solid fa-box-archive" aria-hidden="true"></i> Inactivas / eliminadas</a>
</div>

<form class="list-toolbar" method="get" action="${ctx}/empresas">
  <!-- Mantener la pestaña activa al realizar búsquedas -->
  <input type="hidden" name="tab" value="${param.tab != null ? param.tab : 'activos'}">
  <div class="toolbar-heading">
    <span class="toolbar-icon"><i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i></span>
    <div><strong>Buscar empresas</strong><small>Por nombre de empresa</small></div>
  </div>
  <div class="toolbar-search">
    <i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i>
    <input name="q" id="searchInput" value="<c:out value='${q}'/>" placeholder="Escribe el nombre de una empresa" autocomplete="off">
  </div>
  <button type="submit" class="btn toolbar-submit">Buscar</button>
</form>

<section class="data-panel">
  <div class="data-panel-heading">
    <div>
      <h2>${param.tab == 'inactivos' ? 'Historial de empresas' : 'Directorio de empresas'}</h2>
      <p>Información de contacto y ubicación de las instituciones.</p>
    </div>
    <span class="data-panel-icon"><i class="fa-solid fa-building" aria-hidden="true"></i></span>
  </div>
<div class="table-responsive">
  <table class="styled-table" id="empresasTable">
    <thead>
      <tr>
        <th>Empresa</th>
        <th>Contacto</th>
        <th>Correo</th>
        <th>Teléfono</th>
        <th>Dirección</th>
        <th>Acciones</th>
      </tr>
    </thead>
    <tbody>
      <c:forEach var="e" items="${lista}">
        <tr>
          <td><span class="link-bold"><c:out value="${e.nombre}"/></span></td>
          <td><c:out value="${e.contacto}"/></td>
          <td><c:out value="${e.correo}"/></td>
          <td><c:out value="${e.telefono}"/></td>
          <td><c:out value="${e.direccion}"/></td>
          <td class="acc">
            <c:choose>
              <%-- Pestaña Activos --%>
              <c:when test="${empty param.tab || param.tab == 'activos'}">
                <a href="${ctx}/empresas?accion=editar&id=${e.id}" class="btn-action">Editar</a>
                <button type="button" class="btn-action delete" onclick="abrirModalAccion('eliminar', '${ctx}/empresas?accion=eliminar&id=${e.id}&tab=activos')">Eliminar</button>
              </c:when>
              <%-- Pestaña Inactivos --%>
              <c:otherwise>
                <button type="button" class="btn-action restore" onclick="abrirModalAccion('restaurar', '${ctx}/empresas?accion=restaurar&id=${e.id}&tab=inactivos')">Restaurar</button>
              </c:otherwise>
            </c:choose>
          </td>
        </tr>
      </c:forEach>
      <c:if test="${empty lista}">
        <tr><td colspan="6" class="text-center">No se encontraron empresas registradas en esta sección.</td></tr>
      </c:if>
    </tbody>
  </table>
</div>
</section>

<!-- MODAL DE CONFIRMACIÓN DINÁMICO           -->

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
// Filtrado instantáneo en tiempo real para las empresas
document.getElementById('searchInput').addEventListener('input', function() {
    let filter = this.value.toLowerCase().trim();
    let rows = document.querySelectorAll('#empresasTable tbody tr');

    rows.forEach(row => {
        if (row.cells.length === 1) return;

        let nombre = row.cells[0] ? row.cells[0].textContent.toLowerCase() : '';
        let contacto = row.cells[1] ? row.cells[1].textContent.toLowerCase() : '';
        let correo = row.cells[2] ? row.cells[2].textContent.toLowerCase() : '';
        let direccion = row.cells[4] ? row.cells[4].textContent.toLowerCase() : '';

        if (nombre.includes(filter) || contacto.includes(filter) || correo.includes(filter) || direccion.includes(filter)) {
            row.style.display = '';
        } else {
            row.style.display = 'none';
        }
    });
});

if (window.__empresasModalHandler) {
  window.removeEventListener('click', window.__empresasModalHandler);
}
window.__empresasModalHandler = function (event) {
  const modal = document.getElementById('modalAccion');
  if (modal && event.target === modal) {
    cerrarModalAccion();
  }
};
window.addEventListener('click', window.__empresasModalHandler);

function abrirModalAccion(tipo, urlAccion) {
    const modal = document.getElementById('modalAccion');
    const titulo = document.getElementById('modalTitulo');
    const mensaje = document.getElementById('modalMensaje');
    const btnConfirmar = document.getElementById('btnConfirmarAccion');
    if (!modal) return;

    btnConfirmar.href = urlAccion;

    if (tipo === 'eliminar') {
        titulo.textContent = '¿Desactivar empresa?';
        mensaje.textContent = 'Estás a punto de desactivar esta empresa de forma lógica. Pasará al historial de inactivas.';
        btnConfirmar.className = 'btn danger';
        btnConfirmar.textContent = 'Sí, eliminar';
    } else if (tipo === 'restaurar') {
        titulo.textContent = '¿Restaurar empresa?';
        mensaje.textContent = 'Estás a punto de reactivar esta empresa. Volverá a aparecer en la sección de activas.';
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