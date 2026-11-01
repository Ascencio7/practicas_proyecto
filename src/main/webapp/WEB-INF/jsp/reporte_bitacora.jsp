<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<c:url var="downloadUrl" value="/reportes">
  <c:param name="formato" value="pdf"/>
  <c:param name="tipo" value="bitacora"/>
  <c:param name="practica" value="${practica.id}"/>
</c:url>

<div class="bar">
  <h2><c:out value="${titulo}"/></h2>
  <div class="report-actions">
    <c:if test="${not empty practica}">
      <a class="btn secondary" href="${downloadUrl}"><i class="fa-solid fa-file-pdf" aria-hidden="true"></i> Descargar PDF</a>
    </c:if>
    <a class="btn gris no-print" href="${ctx}/reportes">Volver a reportes</a>
  </div>
</div>

<c:choose>
  <c:when test="${empty practica}">
    <div class="section-container"><p>No se encontró la práctica solicitada.</p></div>
  </c:when>
  <c:otherwise>
    <section class="section-container">
      <h3>Práctica #${practica.id}</h3>
      <p><strong>Estudiante:</strong> <c:out value="${practica.estudiante}"/> (<c:out value="${practica.carnet}"/>) · <strong>Empresa:</strong> <c:out value="${practica.empresa}"/></p>
      <p><strong>Periodo:</strong> <c:out value="${practica.fecha_inicio}"/> — <c:out value="${empty practica.fecha_fin ? 'En curso' : practica.fecha_fin}"/> · <strong>Estado:</strong> <span class="tag ${practica.estado}"><c:out value="${practica.estado}"/></span></p>
    </section>

    <c:set var="totalHoras" value="${0}"/>
    <div class="table-responsive">
      <table class="styled-table">
        <thead><tr><th>Fecha</th><th>Horas</th><th>Actividad</th></tr></thead>
        <tbody>
          <c:forEach var="r" items="${reporte}">
            <c:set var="totalHoras" value="${totalHoras + r.horas}"/>
            <tr><td><c:out value="${r.fecha}"/></td><td><fmt:formatNumber value="${r.horas}" maxFractionDigits="1"/> h</td><td><c:out value="${r.actividad}"/></td></tr>
          </c:forEach>
          <c:if test="${empty reporte}">
            <tr><td colspan="3" class="text-center">Esta práctica todavía no tiene registros en su bitácora.</td></tr>
          </c:if>
        </tbody>
        <tfoot><tr><th>Total registrado</th><th><fmt:formatNumber value="${totalHoras}" maxFractionDigits="1"/> h</th><th></th></tr></tfoot>
      </table>
    </div>
  </c:otherwise>
</c:choose>

<jsp:include page="_footer.jsp"/>
