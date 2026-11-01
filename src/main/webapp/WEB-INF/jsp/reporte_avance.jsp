<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<c:url var="downloadUrl" value="/reportes">
  <c:param name="formato" value="pdf"/>
  <c:param name="tipo" value="avance"/>
  <c:param name="practica" value="${reporte.practica_id}"/>
</c:url>

<div class="bar">
  <h2><c:out value="${titulo}"/></h2>
  <div class="report-actions">
    <c:if test="${not empty reporte}">
      <a class="btn secondary" href="${downloadUrl}"><i class="fa-solid fa-file-pdf" aria-hidden="true"></i> Descargar PDF</a>
    </c:if>
    <a class="btn gris no-print" href="${ctx}/reportes">Volver a reportes</a>
  </div>
</div>

<c:choose>
  <c:when test="${empty reporte}">
    <div class="section-container"><p>No se encontró la práctica solicitada.</p></div>
  </c:when>
  <c:otherwise>
    <section class="section-container">
      <h3>Datos de la práctica #${reporte.practica_id}</h3>
      <div class="report-summary">
        <p><strong>Estudiante:</strong> <c:out value="${reporte.estudiante}"/> (<c:out value="${reporte.carnet}"/>)</p>
        <p><strong>Tipo de carrera:</strong> <c:out value="${reporte.tipo_carrera}"/></p>
        <p><strong>Correo:</strong> <c:out value="${reporte.correo_estudiante}"/> · <strong>Teléfono:</strong> <c:out value="${reporte.telefono_estudiante}"/></p>
        <p><strong>Empresa:</strong> <c:out value="${reporte.empresa}"/> · <strong>Contacto:</strong> <c:out value="${reporte.contacto_empresa}"/></p>
        <p><strong>Tutor:</strong> <c:out value="${reporte.tutor}"/> · <strong>Teléfono empresa:</strong> <c:out value="${reporte.telefono_empresa}"/></p>
        <p><strong>Periodo:</strong> <c:out value="${reporte.fecha_inicio}"/> — <c:out value="${empty reporte.fecha_fin ? 'En curso' : reporte.fecha_fin}"/></p>
        <p><strong>Estado:</strong> <span class="tag ${reporte.estado}"><c:out value="${reporte.estado}"/></span></p>
      </div>
      <div class="report-metrics">
        <div><strong><fmt:formatNumber value="${reporte.horas_hechas}" maxFractionDigits="1"/></strong><span>Horas realizadas</span></div>
        <div><strong><fmt:formatNumber value="${reporte.horas_faltantes}" maxFractionDigits="1"/></strong><span>Horas pendientes</span></div>
        <div><strong><fmt:formatNumber value="${reporte.horas_requeridas}" maxFractionDigits="1"/></strong><span>Horas requeridas</span></div>
        <div><strong><fmt:formatNumber value="${reporte.porcentaje_avance}" maxFractionDigits="1"/>%</strong><span>Avance</span></div>
      </div>
    </section>

    <section class="section-container">
      <h3>Historial de horas</h3>
      <div class="table-responsive">
        <table class="styled-table">
          <thead><tr><th>Fecha</th><th>Horas</th><th>Actividad</th></tr></thead>
          <tbody>
            <c:forEach var="r" items="${bitacora}">
              <tr><td><c:out value="${r.fecha}"/></td><td><fmt:formatNumber value="${r.horas}" maxFractionDigits="1"/> h</td><td><c:out value="${r.actividad}"/></td></tr>
            </c:forEach>
            <c:if test="${empty bitacora}">
              <tr><td colspan="3" class="text-center">Esta práctica todavía no tiene horas registradas.</td></tr>
            </c:if>
          </tbody>
        </table>
      </div>
    </section>
  </c:otherwise>
</c:choose>

<jsp:include page="_footer.jsp"/>
