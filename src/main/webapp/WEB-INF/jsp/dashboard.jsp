<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="_header.jsp"/>

<div class="hero-card">
  <div class="hero-text">
    <h1>Panel Principal — <c:out value="${sessionScope.usuario}"/></h1>
    <p>Resumen general del seguimiento de prácticas profesionales y actividades recientes.</p>
  </div>
  <div class="hero-actions">
    <a class="btn primary" href="${ctx}/practicas?accion=nuevo">+ Nueva práctica</a>
    <a class="btn secondary" href="${ctx}/estudiantes?accion=nuevo">+ Nuevo estudiante</a>
    <a class="btn secondary" href="${ctx}/empresas?accion=nuevo">+ Nueva empresa</a>
  </div>
</div>

<div class="cards-grid">
  <div class="stat-card">
    <div class="ico"><i class="fa-solid fa-user-graduate"></i></div>
    <div><b>${t.estudiantes}</b><small>Estudiantes</small></div>
  </div>
  <div class="stat-card">
    <div class="ico"><i class="fa-solid fa-building"></i></div>
    <div><b>${t.empresas}</b><small>Empresas</small></div>
  </div>
  <div class="stat-card">
    <div class="ico"><i class="fa-solid fa-hourglass-half"></i></div>
    <div><b>${t.en_curso}</b><small>Prácticas en curso</small></div>
  </div>
  <div class="stat-card">
    <div class="ico"><i class="fa-solid fa-circle-check"></i></div>
    <div><b>${t.finalizadas}</b><small>Finalizadas</small></div>
  </div>
  <div class="stat-card">
    <div class="ico"><i class="fa-solid fa-clock"></i></div>
    <div><b>${t.horas}</b><small>Horas totales</small></div>
  </div>
</div>

<div class="section-container">
  <h3>Últimos registros de horas</h3>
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

<jsp:include page="_footer.jsp"/>