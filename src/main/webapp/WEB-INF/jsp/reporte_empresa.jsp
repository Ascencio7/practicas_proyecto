<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<c:url var="downloadUrl" value="/reportes">
  <c:param name="formato" value="pdf"/>
  <c:param name="tipo" value="empresa"/>
  <c:param name="empresa" value="${empresa.id}"/>
</c:url>

<div class="bar">
  <div>
    <h2><c:out value="${titulo}"/></h2>
    <p class="text-muted"><c:out value="${empresa.nombre}"/></p>
  </div>
  <div class="report-actions">
    <c:if test="${not empty empresa}">
      <a class="btn secondary" href="${downloadUrl}"><i class="fa-solid fa-file-pdf" aria-hidden="true"></i> Descargar PDF</a>
    </c:if>
    <a class="btn gris no-print" href="${ctx}/reportes">Volver a reportes</a>
  </div>
</div>

<c:if test="${not empty empresa}">
  <section class="section-container">
    <p><strong>Contacto:</strong> <c:out value="${empresa.contacto}"/> · <strong>Correo:</strong> <c:out value="${empresa.correo}"/> · <strong>Teléfono:</strong> <c:out value="${empresa.telefono}"/></p>
    <p><strong>Dirección:</strong> <c:out value="${empresa.direccion}"/></p>
  </section>
</c:if>

<div class="table-responsive">
  <table class="styled-table">
    <thead>
      <tr><th>Práctica</th><th>Estudiante</th><th>Nivel</th><th>Tutor</th><th>Inicio</th><th>Horas</th><th>Estado</th></tr>
    </thead>
    <tbody>
      <c:forEach var="r" items="${reporte}">
        <tr>
          <td><a class="link-bold" href="${ctx}/reportes?tipo=avance&amp;practica=${r.practica_id}">#${r.practica_id}</a></td>
          <td><small><c:out value="${r.carnet}"/></small><br><c:out value="${r.estudiante}"/></td>
          <td><c:out value="${r.tipo_carrera}"/></td>
          <td><c:out value="${r.tutor}"/></td>
          <td><c:out value="${r.fecha_inicio}"/></td>
          <td><fmt:formatNumber value="${r.horas_hechas}" maxFractionDigits="1"/> / ${r.horas_requeridas} h</td>
          <td><span class="tag ${r.estado}"><c:out value="${r.estado}"/></span></td>
        </tr>
      </c:forEach>
      <c:if test="${empty reporte}">
        <tr><td colspan="7" class="text-center">No hay prácticas activas registradas para esta empresa.</td></tr>
      </c:if>
    </tbody>
  </table>
</div>

<jsp:include page="_footer.jsp"/>
