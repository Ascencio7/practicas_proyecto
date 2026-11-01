<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="_header.jsp"/>

<div class="module-page">
  <header class="page-hero form-page-hero">
    <div class="page-hero-copy">
      <span class="page-eyebrow"><i class="fa-solid fa-briefcase" aria-hidden="true"></i> Gestión académica</span>
      <h1>${empty pr ? 'Nueva práctica' : 'Editar práctica'}</h1>
      <p>Asigna estudiante y empresa, define el periodo y configura las horas requeridas.</p>
    </div>
    <div class="page-hero-art" aria-hidden="true">
      <i class="fa-solid fa-briefcase"></i>
      <i class="fa-solid fa-calendar-check"></i>
    </div>
  </header>

<form class="card-form module-form-card" method="post" action="${ctx}/practicas">
  <div class="form-card-heading">
    <span class="toolbar-icon"><i class="fa-solid fa-clipboard-list" aria-hidden="true"></i></span>
    <div><h2>Datos de la práctica</h2><p>Los campos marcados con * son obligatorios.</p></div>
  </div>
  <input type="hidden" name="id" value="${pr.id}">
  
  <div class="grid-form">
    <!-- SELECCIÓN DE ESTUDIANTE CON BUSCADOR / MODAL -->
    <div class="form-group form-group-wide">
      <label>Estudiante *</label>
      <input type="hidden" id="estudiante_id" name="estudiante_id" value="${pr.estudiante_id}" required>
      
      <div class="estudiante-seleccionada-container selected-entity">
        <div id="estudiante-info" class="selection-info">
          <c:choose>
            <c:when test="${not empty pr.estudiante_id}">
              <c:set var="estudianteEncontrado" value="false"/>
              <c:forEach var="s" items="${estudiantes}">
                <c:if test="${s.id == pr.estudiante_id}">
                  <c:set var="estudianteEncontrado" value="true"/>
                  <strong><c:out value="${s.carnet} -${s.nombre}"/></strong> 
                  <span class="text-muted" id="lbl-tipo-carrera" style="font-size: 0.9rem;" data-tipo="${s.tipo_carrera}">(${s.tipo_carrera})</span>
                </c:if>
              </c:forEach>
              <c:if test="${!estudianteEncontrado}">
                <strong>Estudiante ID: ${pr.estudiante_id}</strong>
              </c:if>
            </c:when>
            <c:otherwise>
              <span id="lbl-tipo-carrera">Ningún estudiante seleccionado...</span>
            </c:otherwise>
          </c:choose>
        </div>
        <button type="button" class="btn" onclick="abrirModalEstudiantes()">Buscar / Cambiar Estudiante</button>
      </div>
    </div>
    
    <!-- SELECCIÓN DE EMPRESA CON BUSCADOR / MODAL -->
    <div class="form-group form-group-wide">
      <label>Empresa *</label>
      <input type="hidden" id="empresa_id" name="empresa_id" value="${pr.empresa_id}" required>
      
      <div class="empresa-seleccionada-container selected-entity">
        <div id="empresa-info" class="selection-info">
          <c:choose>
            <c:when test="${not empty pr.empresa_id}">
              <c:set var="empresaEncontrada" value="false"/>
              <c:forEach var="m" items="${empresas}">
                <c:if test="${m.id == pr.empresa_id}">
                  <c:set var="empresaEncontrada" value="true"/>
                  <c:set var="contactoText" value="${empty m.contacto ? (empty m.CONTACTO ? 'Sin contacto' : m.CONTACTO) : m.contacto}"/>
                  <c:set var="telefonoText" value="${empty m.telefono ? (empty m.TELEFONO ? 'Sin teléfono' : m.TELEFONO) : m.telefono}"/>
                  <strong><c:out value="${m.nombre}"/></strong> (Contacto: <c:out value="${contactoText}"/> - Tel: <c:out value="${telefonoText}"/>)
                </c:if>
              </c:forEach>
              <c:if test="${!empresaEncontrada}">
                <strong>Empresa ID: ${pr.empresa_id}</strong>
              </c:if>
            </c:when>
            <c:otherwise>
              <span>Ninguna empresa seleccionada...</span>
            </c:otherwise>
          </c:choose>
        </div>
        <button type="button" class="btn" onclick="abrirModalEmpresas()">Buscar / Cambiar Empresa</button>
      </div>
    </div>
    
    <div class="form-group">
      <label>Tutor en la Empresa</label>
      <input name="tutor" value="<c:out value='${pr.tutor}'/>" placeholder="Nombre del tutor asignado">
    </div>
    
    <div class="form-group">
      <label>Fecha de Inicio *</label>
      <input type="date" name="fecha_inicio" required value="${pr.fecha_inicio}">
    </div>
    
    <div class="form-group">
      <label>Fecha de Fin</label>
      <input type="date" name="fecha_fin" value="${pr.fecha_fin}">
    </div>
    
    <!-- CAMPO DE HORAS REQUERIDAS CONECTADO AL TIPO DE CARRERA -->
    <div class="form-group">
      <label>Horas Requeridas * <small>(Detecta automáticamente el tipo de carrera)</small></label>
      <select id="horas_requeridas" name="horas_requeridas" class="select-filter" required onfocus="detectarHorasSegunEstudiante()">
        <option value="480" ${pr.horas_requeridas == 480 || empty pr ? 'selected' : ''}>480 Horas (Técnico)</option>
        <option value="650" ${pr.horas_requeridas == 650 ? 'selected' : ''}>650 Horas (Ingeniería)</option>
      </select>
    </div>
    
    <div class="form-group">
      <label>Estado</label>
      <select name="estado">
        <option value="EN_CURSO" ${pr.estado=='EN_CURSO'?'selected':''}>En curso</option>
        <option value="FINALIZADA" ${pr.estado=='FINALIZADA'?'selected':''}>Finalizada</option>
        <option value="CANCELADA" ${pr.estado=='CANCELADA'?'selected':''}>Cancelada</option>
      </select>
    </div>
  </div>
  
  <div class="form-actions">
    <button type="submit" class="btn">Guardar</button>
    <a class="btn gris" href="${ctx}/practicas">Cancelar</a>
  </div>
</form>

<!-- MODAL DE BÚSQUEDA DE ESTUDIANTES -->
<div id="modalEstudiantes" class="modal-overlay" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 1000; justify-content: center; align-items: center;">
  <div style="background: white; width: 90%; max-width: 700px; padding: 20px; border-radius: 8px; max-height: 80vh; display: flex; flex-direction: column;" onclick="event.stopPropagation()">
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px;">
      <h3>Seleccionar Estudiante</h3>
      <button type="button" onclick="cerrarModalEstudiantes()" style="background: none; border: none; font-size: 24px; cursor: pointer; font-weight: bold;">&times;</button>
    </div>
    
    <div style="display: flex; gap: 8px; margin-bottom: 15px;">
      <input type="text" id="filtroEstudianteInput" placeholder="Escribe para filtrar por carnet o nombre..." onkeyup="filtrarEstudiantes()" style="flex-grow: 1; padding: 10px; border: 1px solid #ccc; border-radius: 4px;">
      <button type="button" class="btn gris" onclick="limpiarFiltroEstudiantes()" style="padding: 0 15px;">Limpiar</button>
    </div>
    
    <div style="overflow-y: auto; flex-grow: 1; border: 1px solid #eee;">
      <table style="width: 100%; border-collapse: collapse;" id="tablaEstudiantesModal">
        <thead>
          <tr style="background: #f1f1f1; text-align: left;">
            <th style="padding: 10px;">Carnet</th>
            <th style="padding: 10px;">Nombre</th>
            <th style="padding: 10px;">Nivel / Tipo</th>
            <th style="padding: 10px; text-align: center;">Acción</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="s" items="${estudiantes}">
            <tr class="estudiante-row" data-tipo="${s.tipo_carrera}">
              <td style="padding: 10px; border-bottom: 1px solid #eee; font-weight: bold;"><c:out value="${s.carnet}"/></td>
              <td style="padding: 10px; border-bottom: 1px solid #eee;"><c:out value="${s.nombre}"/></td>
              <td style="padding: 10px; border-bottom: 1px solid #eee;">
                <span class="tag" style="font-size: 0.8rem;"><c:out value="${empty s.tipo_carrera ? 'NO DEFINIDO' : s.tipo_carrera}"/></span>
              </td>
              <td style="padding: 10px; border-bottom: 1px solid #eee; text-align: center;">
                <button type="button" class="btn" style="padding: 5px 10px; font-size: 12px;" 
                  onclick="seleccionarEstudiante('${s.id}', '<c:out value="${s.carnet}"/>', '<c:out value="${s.nombre}"/>', '<c:out value="${s.tipo_carrera}"/>')">
                  Seleccionar
                </button>
              </td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>
  </div>
</div>

<!-- MODAL DE BÚSQUEDA DE EMPRESAS -->
<div id="modalEmpresas" class="modal-overlay" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 1000; justify-content: center; align-items: center;">
  <div style="background: white; width: 90%; max-width: 700px; padding: 20px; border-radius: 8px; max-height: 80vh; display: flex; flex-direction: column;" onclick="event.stopPropagation()">
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px;">
      <h3>Seleccionar Empresa</h3>
      <button type="button" onclick="cerrarModalEmpresas()" style="background: none; border: none; font-size: 24px; cursor: pointer; font-weight: bold;">&times;</button>
    </div>
    
    <div style="display: flex; gap: 8px; margin-bottom: 15px;">
      <input type="text" id="filtroEmpresaInput" placeholder="Escribe para filtrar por nombre, contacto o teléfono..." onkeyup="filtrarEmpresas()" style="flex-grow: 1; padding: 10px; border: 1px solid #ccc; border-radius: 4px;">
      <button type="button" class="btn gris" onclick="limpiarFiltroEmpresas()" style="padding: 0 15px;">Limpiar</button>
    </div>
    
    <div style="overflow-y: auto; flex-grow: 1; border: 1px solid #eee;">
      <table style="width: 100%; border-collapse: collapse;" id="tablaEmpresasModal">
        <thead>
          <tr style="background: #f1f1f1; text-align: left;">
            <th style="padding: 10px;">Nombre</th>
            <th style="padding: 10px;">Contacto</th>
            <th style="padding: 10px;">Teléfono</th>
            <th style="padding: 10px; text-align: center;">Acción</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="m" items="${empresas}">
            <c:set var="contactoText" value="${empty m.contacto ? (empty m.CONTACTO ? 'Sin contacto' : m.CONTACTO) : m.contacto}"/>
            <c:set var="telefonoText" value="${empty m.telefono ? (empty m.TELEFONO ? 'Sin teléfono' : m.TELEFONO) : m.telefono}"/>
            
            <tr class="empresa-row">
              <td style="padding: 10px; border-bottom: 1px solid #eee;"><c:out value="${m.nombre}"/></td>
              <td style="padding: 10px; border-bottom: 1px solid #eee;"><c:out value="${contactoText}"/></td>
              <td style="padding: 10px; border-bottom: 1px solid #eee;"><c:out value="${telefonoText}"/></td>
              <td style="padding: 10px; border-bottom: 1px solid #eee; text-align: center;">
                <button type="button" class="btn" style="padding: 5px 10px; font-size: 12px;" 
                  onclick="seleccionarEmpresa('${m.id}', '<c:out value="${m.nombre}"/>', '<c:out value="${contactoText}"/>', '<c:out value="${telefonoText}"/>')">
                  Seleccionar
                </button>
              </td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>
  </div>
</div>

<script>
// Funciones para el Modal de Estudiantes
function abrirModalEstudiantes() {
  document.getElementById('filtroEstudianteInput').value = '';
  filtrarEstudiantes();
  document.getElementById('modalEstudiantes').style.display = 'flex';
  document.getElementById('filtroEstudianteInput').focus();
}

function cerrarModalEstudiantes() {
  document.getElementById('modalEstudiantes').style.display = 'none';
}

function limpiarFiltroEstudiantes() {
  document.getElementById('filtroEstudianteInput').value = '';
  filtrarEstudiantes();
  document.getElementById('filtroEstudianteInput').focus();
}

function seleccionarEstudiante(id, carnet, nombre, tipoCarrera) {
  document.getElementById('estudiante_id').value = id;
  document.getElementById('estudiante-info').innerHTML = `<strong>\${carnet} - \${nombre}</strong> <span class="text-muted" id="lbl-tipo-carrera" data-tipo="\${tipoCarrera}">(\${tipoCarrera})</span>`;
  
  // Asignar automáticamente las horas requeridas de inmediato al seleccionar el alumno
  aplicarHorasSegunTipo(tipoCarrera);
  
  cerrarModalEstudiantes();
}

// Detección automática al enfocar/seleccionar el campo Horas Requeridas
function detectarHorasSegunEstudiante() {
  const lblTipo = document.getElementById('lbl-tipo-carrera');
  if (lblTipo && lblTipo.dataset.tipo) {
    aplicarHorasSegunTipo(lblTipo.dataset.tipo);
  }
}

function aplicarHorasSegunTipo(tipoCarrera) {
  const selectHoras = document.getElementById('horas_requeridas');
  if (tipoCarrera === 'INGENIERIA') {
    selectHoras.value = '650';
  } else if (tipoCarrera === 'TECNICO') {
    selectHoras.value = '480';
  }
}

function filtrarEstudiantes() {
  const filtro = document.getElementById('filtroEstudianteInput').value.toLowerCase();
  const filas = document.querySelectorAll('.estudiante-row');
  
  filas.forEach(fila => {
    const textoFila = fila.textContent.toLowerCase();
    if (textoFila.includes(filtro)) {
      fila.style.display = '';
    } else {
      fila.style.display = 'none';
    }
  });
}

// Funciones para el Modal de Empresas
function abrirModalEmpresas() {
  document.getElementById('filtroEmpresaInput').value = '';
  filtrarEmpresas();
  document.getElementById('modalEmpresas').style.display = 'flex';
  document.getElementById('filtroEmpresaInput').focus();
}

function cerrarModalEmpresas() {
  document.getElementById('modalEmpresas').style.display = 'none';
}

function limpiarFiltroEmpresas() {
  document.getElementById('filtroEmpresaInput').value = '';
  filtrarEmpresas();
  document.getElementById('filtroEmpresaInput').focus();
}

function seleccionarEmpresa(id, nombre, contacto, telefono) {
  document.getElementById('empresa_id').value = id;
  document.getElementById('empresa-info').innerHTML = `<strong>\${nombre}</strong> (Contacto: \${contacto} - Tel: \${telefono})`;
  cerrarModalEmpresas();
}

function filtrarEmpresas() {
  const filtro = document.getElementById('filtroEmpresaInput').value.toLowerCase();
  const filas = document.querySelectorAll('.empresa-row');
  
  filas.forEach(fila => {
    const textoFila = fila.textContent.toLowerCase();
    if (textoFila.includes(filtro)) {
      fila.style.display = '';
    } else {
      fila.style.display = 'none';
    }
  });
}

// Permitir cerrar los modales haciendo clic en el fondo oscuro exterior
window.addEventListener('click', function(event) {
  const modalEstudiantes = document.getElementById('modalEstudiantes');
  const modalEmpresas = document.getElementById('modalEmpresas');
  
  if (event.target === modalEstudiantes) {
    cerrarModalEstudiantes();
  }
  if (event.target === modalEmpresas) {
    cerrarModalEmpresas();
  }
});
</script>

</div>
<jsp:include page="_footer.jsp"/>