<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<c:url var="downloadUrl" value="/reportes">
  <c:param name="formato" value="pdf"/>
  <c:param name="tipo" value="general"/>
  <c:param name="estado" value="${estado}"/>
  <c:param name="tipo_carrera" value="${tipoCarrera}"/>
</c:url>

<div class="bar">
  <div>
    <h2><c:out value="${titulo}"/></h2>
    <p class="text-muted">
      Filtros:
      <c:out value="${empty estado ? 'todos los estados' : estado}"/> ·
      <c:out value="${empty tipoCarrera ? 'todos los niveles' : tipoCarrera}"/>
    </p>
  </div>
  <div class="report-actions">
    <a class="btn secondary" href="${downloadUrl}"><i class="fa-solid fa-file-pdf" aria-hidden="true"></i> Descargar PDF</a>
    <a class="btn gris no-print" href="${ctx}/reportes">Volver a reportes</a>
  </div>
</div>

<div class="table-responsive">
  <table class="styled-table">
    <thead>
      <tr>
        <th>Estudiante</th>
        <th>Carrera</th>
        <th>Empresa</th>
        <th>Tutor</th>
        <th>Fechas</th>
        <th>Horas</th>
        <th>Avance</th>
        <th>Estado</th>
      </tr>
    </thead>
    <tbody>
      <c:forEach var="r" items="${reporte}">
        <tr>
          <td><small><c:out value="${r.carnet}"/></small><br><b><c:out value="${r.estudiante}"/></b></td>
          <td><c:out value="${r.tipo_carrera}"/><br><small><c:out value="${r.carrera}"/></small></td>
          <td><c:out value="${r.empresa}"/></td>
          <td><c:out value="${r.tutor}"/></td>
          <td><c:out value="${r.fecha_inicio}"/> — <c:out value="${empty r.fecha_fin ? 'En curso' : r.fecha_fin}"/></td>
          <td><fmt:formatNumber value="${r.horas_hechas}" maxFractionDigits="1"/> / ${r.horas_requeridas} h<br><small>Faltan <fmt:formatNumber value="${r.horas_faltantes}" maxFractionDigits="1"/> h</small></td>
          <td><fmt:formatNumber value="${r.porcentaje_avance}" maxFractionDigits="1"/>%</td>
          <td><span class="tag ${r.estado}"><c:out value="${r.estado}"/></span></td>
        </tr>
      </c:forEach>
      <c:if test="${empty reporte}">
        <tr><td colspan="8" class="text-center">No hay prácticas que coincidan con los filtros seleccionados.</td></tr>
      </c:if>
    </tbody>
  </table>
</div>

<jsp:include page="_footer.jsp"/>
