<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="module-page">
  <header class="page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-briefcase" aria-hidden="true"></i> Gestión académica</span>
      <h1>Prácticas profesionales</h1>
      <p>Administra asignaciones, consulta avances y da seguimiento a cada estudiante.</p>
    </div>
    <div class="page-hero-side">
      <a class="btn page-hero-button" href="${ctx}/practicas?accion=nuevo"><i class="fa-solid fa-plus" aria-hidden="true"></i> Nueva práctica</a>
      <div class="page-hero-art" aria-hidden="true">
        <i class="fa-solid fa-briefcase"></i>
        <i class="fa-solid fa-chart-line"></i>
      </div>
    </div>
  </header>

<!-- ========================================== -->
<!-- PESTAÑAS DE ACTIVOS E INACTIVOS            -->
<!-- ========================================== -->
<div class="tabs-container">
  <a href="${ctx}/practicas?tab=activos" class="module-tab ${empty param.tab || param.tab == 'activos' ? 'on' : ''}"><i class="fa-solid fa-circle-check" aria-hidden="true"></i> Activas</a>
  <a href="${ctx}/practicas?tab=inactivos" class="module-tab ${param.tab == 'inactivos' ? 'on' : ''}"><i class="fa-solid fa-box-archive" aria-hidden="true"></i> Inactivas / eliminadas</a>
</div>

<form class="list-toolbar" method="get" action="${ctx}/practicas" id="filterForm">
  <!-- Mantener la pestaña activa al filtrar por estado -->
  <input type="hidden" name="tab" value="${param.tab != null ? param.tab : 'activos'}">
  <div class="toolbar-heading">
    <span class="toolbar-icon"><i class="fa-solid fa-sliders" aria-hidden="true"></i></span>
    <div><strong>Filtrar prácticas</strong><small>Refina la lista por estado</small></div>
  </div>
  <select name="estado" id="estadoSelect" class="select-filter" aria-label="Filtrar por estado">
    <option value="">Todos los estados</option>
    <option value="EN_CURSO" ${estado=='EN_CURSO'?'selected':''}>En curso</option>
    <option value="FINALIZADA" ${estado=='FINALIZADA'?'selected':''}>Finalizada</option>
    <option value="CANCELADA" ${estado=='CANCELADA'?'selected':''}>Cancelada</option>
  </select>
  <button type="submit" class="btn toolbar-submit"><i class="fa-solid fa-filter" aria-hidden="true"></i> Aplicar filtro</button>
</form>

<section class="data-panel">
  <div class="data-panel-heading">
    <div>
      <h2>${param.tab == 'inactivos' ? 'Historial de prácticas' : 'Listado de prácticas'}</h2>
      <p>Revisa el estado y el avance de cada práctica.</p>
    </div>
    <span class="data-panel-icon"><i class="fa-solid fa-list-check" aria-hidden="true"></i></span>
  </div>
<div class="table-responsive">
  <table class="styled-table">
    <thead>
      <tr>
        <th>Estudiante</th>
        <th>Empresa</th>
        <th>Inicio</th>
        <th>Estado</th>
        <th>Avance</th>
        <th>Acciones</th>
      </tr>
    </thead>
    <tbody>
      <c:forEach var="p" items="${lista}">
        <fmt:formatNumber var="pct" value="${p.horas_hechas * 100 / p.horas_requeridas}" maxFractionDigits="0" groupingUsed="false"/>
        <tr>
          <td><small><c:out value="${p.carnet}"/></small><br><b><c:out value="${p.estudiante}"/></b></td>
          <td><b><c:out value="${p.empresa}"/></b><br><small class="text-muted">Tutor: <c:out value="${p.tutor}"/></small></td>
          <td>${p.fecha_inicio}</td>
          <td><span class="tag ${p.estado}">${p.estado}</span></td>
          <td>
            <div class="pbg"><div class="pfg" style="width:${pct > 100 ? 100 : pct}%"></div></div>
            <small class="text-muted">${p.horas_hechas} / ${p.horas_requeridas} h (${pct}%)</small>
          </td>
          <td class="acc">
            <c:choose>
              <%-- Si estamos en la pestaña de activos --%>
              <c:when test="${empty param.tab || param.tab == 'activos'}">
                <a href="${ctx}/registros?practica=${p.id}" class="btn-action log"><i class="fa-solid fa-book-open" aria-hidden="true"></i> Bitácora</a>
                <a href="${ctx}/practicas?accion=editar&id=${p.id}" class="btn-action edit"><i class="fa-solid fa-pen" aria-hidden="true"></i> Editar</a>
                <button type="button" class="btn-action delete" onclick="abrirModalAccion('eliminar', '${ctx}/practicas?accion=eliminar&id=${p.id}')"><i class="fa-solid fa-trash" aria-hidden="true"></i> Eliminar</button>
              </c:when>
              <%-- Si estamos en la pestaña de inactivos --%>
              <c:otherwise>
                <button type="button" class="btn-action restore" onclick="abrirModalAccion('restaurar', '${ctx}/practicas?accion=restaurar&id=${p.id}')">Restaurar</button>
              </c:otherwise>
            </c:choose>
          </td>
        </tr>
      </c:forEach>
      <c:if test="${empty lista}">
        <tr><td colspan="6" class="text-center">Sin prácticas registradas en esta sección.</td></tr>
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

<!-- Script para controlar el modal dinámico (Eliminar / Restaurar) -->
<script>
  if (window.__practicasModalHandler) {
    window.removeEventListener('click', window.__practicasModalHandler);
  }
  window.__practicasModalHandler = function (event) {
    const modal = document.getElementById('modalAccion');
    if (modal && event.target === modal) {
      cerrarModalAccion();
    }
  };
  window.addEventListener('click', window.__practicasModalHandler);

  function abrirModalAccion(tipo, urlAccion) {
    const modal = document.getElementById('modalAccion');
    const titulo = document.getElementById('modalTitulo');
    const mensaje = document.getElementById('modalMensaje');
    const btnConfirmar = document.getElementById('btnConfirmarAccion');
    if (!modal) return;

    btnConfirmar.href = urlAccion;

    if (tipo === 'eliminar') {
      titulo.textContent = '¿Eliminar práctica?';
      mensaje.textContent = 'Estás a punto de desactivar esta práctica de forma lógica. Pasará al historial de inactivos.';
      btnConfirmar.className = 'btn danger';
      btnConfirmar.textContent = 'Sí, eliminar';
    } else if (tipo === 'restaurar') {
      titulo.textContent = '¿Restaurar práctica?';
      mensaje.textContent = 'Estás a punto de reactivar esta práctica. Volverá a aparecer en la sección de activas.';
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