<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="_header.jsp"/>

<div class="module-page dashboard-page">
  <header class="page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-house" aria-hidden="true"></i> Panel de seguimiento</span>
      <h1>Bienvenido, <c:out value="${sessionScope.usuario}"/></h1>
      <p>Consulta el estado de las prácticas y mantén al día las actividades del sistema.</p>
    </div>
    <div class="page-hero-art" aria-hidden="true">
      <i class="fa-solid fa-graduation-cap"></i>
      <i class="fa-solid fa-chart-line"></i>
    </div>
  </header>
  <div class="dashboard-actions">
    <a class="btn primary" href="${ctx}/practicas?accion=nuevo">+ Nueva práctica</a>
    <a class="btn secondary" href="${ctx}/estudiantes?accion=nuevo">+ Nuevo estudiante</a>
    <a class="btn secondary" href="${ctx}/empresas?accion=nuevo">+ Nueva empresa</a>
    <a class="btn secondary" href="${ctx}/reportes">Ver reportes</a>
  </div>

<div class="cards-grid">
  <div class="stat-card stat-students">
    <div class="ico"><i class="fa-solid fa-user-graduate" aria-hidden="true"></i></div>
    <div><b>${t.estudiantes}</b><small>Estudiantes</small></div>
</div>
  <div class="stat-card stat-companies">
    <div class="ico"><i class="fa-solid fa-building" aria-hidden="true"></i></div>
    <div><b>${t.empresas}</b><small>Empresas</small></div>
  </div>
  <div class="stat-card stat-progress">
    <div class="ico"><i class="fa-solid fa-hourglass-half" aria-hidden="true"></i></div>
    <div><b>${t.en_curso}</b><small>Prácticas en curso</small></div>
  </div>
  <div class="stat-card stat-completed">
    <div class="ico"><i class="fa-solid fa-circle-check" aria-hidden="true"></i></div>
    <div><b>${t.finalizadas}</b><small>Finalizadas</small></div>
  </div>
  <div class="stat-card stat-hours">
    <div class="ico"><i class="fa-solid fa-clock" aria-hidden="true"></i></div>
    <div><b>${t.horas}</b><small>Horas totales</small></div>
  </div>
</div>

<div class="section-container">
  <div class="section-title-row">
    <div>
      <span class="page-eyebrow"><i class="fa-solid fa-clock-rotate-left" aria-hidden="true"></i> Actividad reciente</span>
      <h2>Últimos registros de horas</h2>
    </div>
    <a class="text-link" href="${ctx}/practicas">Ver prácticas <i class="fa-solid fa-arrow-right" aria-hidden="true"></i></a>
  </div>
  <div class="table-responsive">
    <table class="styled-table">
      <thead>
        <tr>
          <th>Fecha</th>
          <th>Estudiante</th>
          <th>Horas</th>
          <th>Actividad</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="r" items="${recientes}">
          <tr>
            <td>${r.fecha}</td>
            <td><a href="${ctx}/registros?practica=${r.practica_id}" class="link-bold"><c:out value="${r.estudiante}"/></a></td>
            <td><span class="badge-horas"><b>${r.horas}</b> h</span></td>
            <td><c:out value="${r.actividad}"/></td>
          </tr>
        </c:forEach>
        <c:if test="${empty recientes}">
          <tr><td colspan="4" class="text-center">Aún no hay registros de horas recientes.</td></tr>
        </c:if>
      </tbody>
    </table>
  </div>
</div>

 </div>
<jsp:include page="_footer.jsp"/>