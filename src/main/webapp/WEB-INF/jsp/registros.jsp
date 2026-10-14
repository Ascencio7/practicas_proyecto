<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>
<fmt:formatNumber var="pct" value="${pr.horas_hechas * 100 / pr.horas_requeridas}" maxFractionDigits="0" groupingUsed="false"/>

<div class="bar">
  <h2>Bitácora de Horas</h2>
  <a class="btn gris" href="${ctx}/practicas">← Volver a Prácticas</a>
</div>

<div class="card-form">
  <div style="margin-bottom: 10px;">
    <b><c:out value="${pr.carnet} - ${pr.estudiante}"/></b> en <b><c:out value="${pr.empresa}"/></b>
    <span class="tag ${pr.estado}" style="margin-left: 10px;">${pr.estado}</span>
  </div>
  <div class="pbg" style="max-width:100%"><div class="pfg" style="width:${pct > 100 ? 100 : pct}%"></div></div>
  <small>${pr.horas_hechas} de ${pr.horas_requeridas} horas completadas (${pct}%)</small>
</div>

<c:if test="${pr.estado == 'EN_CURSO'}">
<form class="card-form" method="post" action="${ctx}/registros">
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
            <a class="btn-action delete" href="${ctx}/registros?accion=eliminar&id=${r.id}&practica=${pr.id}" onclick="return confirm('¿Está seguro de eliminar este registro?')">Eliminar</a>
          </td>
        </tr>
      </c:forEach>
      <c:if test="${empty lista}">
        <tr><td colspan="4" class="text-center">No hay horas registradas en esta bitácora.</td></tr>
      </c:if>
    </tbody>
  </table>
</div>

<jsp:include page="_footer.jsp"/>