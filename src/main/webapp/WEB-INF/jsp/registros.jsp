<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>
<fmt:formatNumber var="pct" value="${pr.horas_hechas * 100 / pr.horas_requeridas}" maxFractionDigits="0" groupingUsed="false"/>

<div class="module-page">
  <header class="page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-book-open" aria-hidden="true"></i> Seguimiento de actividades</span>
      <h1>Bitácora de horas</h1>
      <p>Consulta y registra las actividades realizadas durante la práctica profesional.</p>
    </div>
    <div class="page-hero-side">
      <a class="btn page-hero-button" href="${ctx}/practicas"><i class="fa-solid fa-arrow-left" aria-hidden="true"></i> Volver a prácticas</a>
      <div class="page-hero-art" aria-hidden="true">
        <i class="fa-solid fa-book-open"></i>
        <i class="fa-solid fa-clock"></i>
      </div>
    </div>
  </header>

<section class="section-container practice-summary">
  <div style="margin-bottom: 10px;">
    <b><c:out value="${pr.carnet} - ${pr.estudiante}"/></b> en <b><c:out value="${pr.empresa}"/></b>
    <span class="tag ${pr.estado}" style="margin-left: 10px;">${pr.estado}</span>
  </div>
  <div class="pbg" style="max-width:100%"><div class="pfg" style="width:${pct > 100 ? 100 : pct}%"></div></div>
  <small>${pr.horas_hechas} de ${pr.horas_requeridas} horas completadas (${pct}%)</small>
</section>

<c:if test="${pr.estado == 'EN_CURSO'}">
<form class="card-form module-form-card" method="post" action="${ctx}/registros">
  <div class="form-card-heading">
    <span class="toolbar-icon"><i class="fa-solid fa-square-plus" aria-hidden="true"></i></span>
    <div><h2>Registrar actividad</h2><p>Agrega la fecha, duración y descripción del trabajo realizado.</p></div>
  </div>
  <input type="hidden" name="practica" value="${pr.id}">
  <div class="grid-form">
    <div class="form-group"><label>Fecha *</label><input type="date" name="fecha" required></div>
    <div class="form-group"><label>Horas *</label><input type="number" name="horas" step="0.5" min="0.5" max="24" required placeholder="Ej. 4.0"></div>
  </div>
  <div class="form-group" style="margin-top: 12px;">
    <label>Actividad Realizada *</label>
    <textarea name="actividad" rows="3" required placeholder="Describa las actividades desarrolladas..."></textarea>
  </div>
  <div class="form-actions">
    <button type="submit" class="btn">Registrar Horas</button>
  </div>
</form>
</c:if>

<section class="data-panel">
  <div class="data-panel-heading">
    <div>
      <h2>Historial de actividades</h2>
      <p>Registros de horas asociados a esta práctica.</p>
    </div>
    <span class="data-panel-icon"><i class="fa-solid fa-clock-rotate-left" aria-hidden="true"></i></span>
  </div>
<div class="table-responsive">
  <table class="styled-table">
    <thead>
      <tr>
        <th>Fecha</th>
        <th>Horas</th>
        <th>Actividad</th>
        <th>Acciones</th>
      </tr>
    </thead>
    <tbody>
      <c:forEach var="r" items="${lista}">
        <tr>
          <td>${r.fecha}</td>
          <td><span class="badge-horas"><b>${r.horas}</b> h</span></td>
          <td><c:out value="${r.actividad}"/></td>
          <td class="acc">
            <button type="button" class="btn-action delete"
                    aria-haspopup="dialog" aria-controls="modalEliminarRegistro"
                    onclick="abrirConfirmacionEliminacion('${ctx}/registros?accion=eliminar&amp;id=${r.id}&amp;practica=${pr.id}')">
              <i class="fa-solid fa-trash" aria-hidden="true"></i> Eliminar
            </button>
          </td>
        </tr>
      </c:forEach>
      <c:if test="${empty lista}">
        <tr><td colspan="4" class="text-center">No hay horas registradas en esta bitácora.</td></tr>
      </c:if>
    </tbody>
  </table>
</div>
</section>

<div id="modalEliminarRegistro" class="custom-modal-overlay" style="display: none;"
     role="presentation" onclick="cerrarConfirmacionEliminacion(event)">
  <section class="custom-modal-card" role="alertdialog" aria-modal="true"
           aria-labelledby="modalEliminarTitulo" aria-describedby="modalEliminarMensaje"
           onclick="event.stopPropagation()">
    <div class="modal-header">
      <h3 id="modalEliminarTitulo">¿Eliminar registro?</h3>
    </div>
    <div class="modal-body">
      <p id="modalEliminarMensaje">Esta acción eliminará el registro de horas de la bitácora.</p>
    </div>
    <div class="modal-footer">
      <button id="cancelarEliminarRegistro" type="button" class="btn secondary"
              onclick="cerrarConfirmacionEliminacion()">Cancelar</button>
      <a id="confirmarEliminarRegistro" href="#" class="btn danger">
        <i class="fa-solid fa-trash" aria-hidden="true"></i> Sí, eliminar
      </a>
    </div>
  </section>
</div>

<script>
  let botonEliminarAnterior = null;

  // FIX: no movemos el modal al body, ya está dentro de module-page
  //      (evita IDs duplicados entre navegaciones SPA).

  function abrirConfirmacionEliminacion(url) {
    const modal = document.getElementById('modalEliminarRegistro');
    if (!modal) return;
    botonEliminarAnterior = document.activeElement;
    document.getElementById('confirmarEliminarRegistro').href = url;
    modal.style.display = 'flex';
    const cancelar = document.getElementById('cancelarEliminarRegistro');
    if (cancelar) cancelar.focus();
  }

  function cerrarConfirmacionEliminacion(event) {
    if (event && event.target !== event.currentTarget) {
      return;
    }
    const modal = document.getElementById('modalEliminarRegistro');
    if (modal) modal.style.display = 'none';
    if (botonEliminarAnterior) {
      botonEliminarAnterior.focus();
      botonEliminarAnterior = null;
    }
  }

  // FIX: usar addEventListener con nombre único para no sobrescribir handlers previos.
  if (window.__registrosKeyHandler) {
    document.removeEventListener('keydown', window.__registrosKeyHandler);
  }
  window.__registrosKeyHandler = function (event) {
    const modal = document.getElementById('modalEliminarRegistro');
    if (event.key === 'Escape' && modal && modal.style.display === 'flex') {
      cerrarConfirmacionEliminacion();
    }
  };
  document.addEventListener('keydown', window.__registrosKeyHandler);
</script>

</div>
<jsp:include page="_footer.jsp"/>