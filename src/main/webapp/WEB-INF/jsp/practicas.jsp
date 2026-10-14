<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="bar">
  <h2>Prácticas Profesionales</h2>
  <a class="btn primary" href="${ctx}/practicas?accion=nuevo">+ Nueva práctica</a>
</div>

<!-- ========================================== -->
<!-- PESTAÑAS DE ACTIVOS E INACTIVOS            -->
<!-- ========================================== -->
<div class="tabs-container" style="margin-bottom: 20px; display: flex; gap: 10px; border-bottom: 2px solid #e9ecef; padding-bottom: 10px;">
  <a href="${ctx}/practicas?tab=activos" class="btn ${empty param.tab || param.tab == 'activos' ? 'primary' : 'secondary'}">Activas</a>
  <a href="${ctx}/practicas?tab=inactivos" class="btn ${param.tab == 'inactivos' ? 'primary' : 'secondary'}">Inactivas / Eliminadas</a>
</div>

<form class="search-bar" method="get" action="${ctx}/practicas" id="filterForm">
  <!-- Mantener la pestaña activa al filtrar por estado -->
  <input type="hidden" name="tab" value="${param.tab != null ? param.tab : 'activos'}">
  
  <select name="estado" id="estadoSelect" class="select-filter" onchange="document.getElementById('filterForm').submit();">
    <option value="">Todos los estados</option>
    <option value="EN_CURSO" ${estado=='EN_CURSO'?'selected':''}>En curso</option>
    <option value="FINALIZADA" ${estado=='FINALIZADA'?'selected':''}>Finalizada</option>
    <option value="CANCELADA" ${estado=='CANCELADA'?'selected':''}>Cancelada</option>
  </select>
  <button type="submit" class="btn secondary">Filtrar</button>
</form>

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
                <a href="${ctx}/registros?practica=${p.id}" class="btn-action log">Bitácora</a>
                <a href="${ctx}/practicas?accion=editar&id=${p.id}" class="btn-action edit">Editar</a>
                <button type="button" class="btn-action delete" onclick="abrirModalAccion('eliminar', '${ctx}/practicas?accion=eliminar&id=${p.id}')">Eliminar</button>
              </c:when>
              <%-- Si estamos en la pestaña de inactivos --%>
              <c:otherwise>
                <button type="button" class="btn-action edit" style="background-color: #28a745; color: white; border: none; cursor: pointer;" onclick="abrirModalAccion('restaurar', '${ctx}/practicas?accion=restaurar&id=${p.id}')">Restaurar</button>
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

<!-- Script para controlar el modal dinámico (Eliminar / Restaurar) -->
<script>
  function abrirModalAccion(tipo, urlAccion) {
    const modal = document.getElementById('modalAccion');
    const titulo = document.getElementById('modalTitulo');
    const mensaje = document.getElementById('modalMensaje');
    const btnConfirmar = document.getElementById('btnConfirmarAccion');
    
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