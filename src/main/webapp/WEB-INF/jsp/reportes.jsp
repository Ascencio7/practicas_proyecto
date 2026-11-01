<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="_header.jsp"/>

<div class="reports-page">
  <header class="reports-hero">
    <div class="reports-hero-copy">
      <span class="reports-eyebrow"><i class="fa-solid fa-chart-line" aria-hidden="true"></i> Seguimiento académico</span>
      <h1>Centro de reportes</h1>
      <p>Encuentra información clara sobre el avance, las horas y las actividades de cada práctica.</p>
    </div>
    <div class="reports-hero-art" aria-hidden="true">
      <i class="fa-solid fa-file-lines"></i>
      <i class="fa-solid fa-chart-pie"></i>
      <i class="fa-solid fa-clock"></i>
    </div>
  </header>

  <div class="reports-section-heading">
    <div>
      <h2>¿Qué información necesitas?</h2>
      <p>Elige un reporte, completa los filtros y descarga el resultado en PDF.</p>
    </div>
    <span class="reports-count"><i class="fa-solid fa-layer-group" aria-hidden="true"></i> 4 reportes disponibles</span>
  </div>

  <div class="reports-grid">
    <section class="report-card report-card-featured">
      <div class="report-card-heading">
        <span class="report-icon report-icon-blue"><i class="fa-solid fa-chart-column" aria-hidden="true"></i></span>
        <div>
          <span class="report-card-kicker">01 · Panorama completo</span>
          <h3>Reporte general de prácticas</h3>
        </div>
      </div>
      <p class="report-card-description">Compara las horas realizadas, el avance y el estado de las prácticas en un solo resumen.</p>
      <form class="report-form report-form-featured" method="get" action="${ctx}/reportes">
      <input type="hidden" name="tipo" value="general">
        <div class="report-field">
          <label for="estado">Estado de práctica</label>
          <select id="estado" name="estado">
            <option value="">Todos los estados</option>
            <option value="EN_CURSO">En curso</option>
            <option value="FINALIZADA">Finalizada</option>
            <option value="CANCELADA">Cancelada</option>
          </select>
        </div>
        <div class="report-field">
          <label for="tipo_carrera">Nivel de carrera</label>
          <select id="tipo_carrera" name="tipo_carrera">
            <option value="">Todos los niveles</option>
            <option value="TECNICO">Técnico</option>
            <option value="INGENIERIA">Ingeniería</option>
          </select>
        </div>
        <button type="submit" class="btn report-submit"><i class="fa-solid fa-arrow-right" aria-hidden="true"></i> Generar reporte</button>
      </form>
    </section>

    <section class="report-card">
      <div class="report-card-heading">
        <span class="report-icon report-icon-violet"><i class="fa-solid fa-chart-pie" aria-hidden="true"></i></span>
        <div>
          <span class="report-card-kicker">02 · Progreso individual</span>
          <h3>Avance de práctica</h3>
        </div>
      </div>
      <p class="report-card-description">Consulta el progreso, los datos de contacto y las horas pendientes de una práctica.</p>
      <form class="report-form" method="get" action="${ctx}/reportes">
      <input type="hidden" name="tipo" value="avance">
        <div class="report-field">
        <label for="practica-avance">Busca estudiante o empresa</label>
        <div class="report-autocomplete" data-report-autocomplete>
          <input id="practica-avance" class="report-autocomplete-input" type="text"
                 placeholder="Escribe un nombre para buscar" autocomplete="off"
                 role="combobox" aria-autocomplete="list" aria-expanded="false"
                 aria-controls="practica-avance-opciones" required>
          <input type="hidden" name="practica">
          <div id="practica-avance-opciones" class="report-autocomplete-options" role="listbox" hidden>
            <c:forEach var="p" items="${practicas}">
              <button type="button" class="report-autocomplete-option" role="option"
                      data-value="${p.id}" data-label="<c:out value='#${p.id} — ${p.estudiante} (${p.empresa})'/>">
                <strong><c:out value="${p.estudiante}"/></strong>
                <span><c:out value="${p.empresa}"/> · Práctica #${p.id}</span>
              </button>
            </c:forEach>
          </div>
          <p class="report-autocomplete-empty" role="status" hidden>No hay coincidencias. Prueba con otro nombre.</p>
        </div>
      </div>
      <button type="submit" class="btn report-submit"><i class="fa-solid fa-arrow-right" aria-hidden="true"></i> Consultar avance</button>
      </form>
    </section>

    <section class="report-card">
      <div class="report-card-heading">
        <span class="report-icon report-icon-green"><i class="fa-solid fa-building" aria-hidden="true"></i></span>
        <div>
          <span class="report-card-kicker">03 · Vinculación empresarial</span>
          <h3>Prácticas por empresa</h3>
        </div>
      </div>
      <p class="report-card-description">Revisa los pasantes activos, tutores y horas registradas en una empresa.</p>
      <form class="report-form" method="get" action="${ctx}/reportes">
      <input type="hidden" name="tipo" value="empresa">
        <div class="report-field">
        <label for="empresa-busqueda">Busca una empresa</label>
        <div class="report-autocomplete" data-report-autocomplete>
          <input id="empresa-busqueda" class="report-autocomplete-input" type="text"
                 placeholder="Escribe el nombre de la empresa" autocomplete="off"
                 role="combobox" aria-autocomplete="list" aria-expanded="false"
                 aria-controls="empresa-opciones" required>
          <input type="hidden" name="empresa">
          <div id="empresa-opciones" class="report-autocomplete-options" role="listbox" hidden>
            <c:forEach var="e" items="${empresas}">
              <button type="button" class="report-autocomplete-option" role="option"
                      data-value="${e.id}" data-label="<c:out value='${e.nombre}'/>">
                <strong><c:out value="${e.nombre}"/></strong>
                <span>Empresa</span>
              </button>
            </c:forEach>
          </div>
          <p class="report-autocomplete-empty" role="status" hidden>No hay coincidencias. Prueba con otro nombre.</p>
        </div>
      </div>
      <button type="submit" class="btn report-submit"><i class="fa-solid fa-arrow-right" aria-hidden="true"></i> Ver prácticas</button>
      </form>
    </section>

    <section class="report-card">
      <div class="report-card-heading">
        <span class="report-icon report-icon-amber"><i class="fa-solid fa-book-open" aria-hidden="true"></i></span>
        <div>
          <span class="report-card-kicker">04 · Registro de actividades</span>
          <h3>Bitácora detallada</h3>
        </div>
      </div>
      <p class="report-card-description">Consulta el historial de fechas, actividades y horas reportadas.</p>
      <form class="report-form" method="get" action="${ctx}/reportes">
      <input type="hidden" name="tipo" value="bitacora">
        <div class="report-field">
        <label for="practica-bitacora">Busca estudiante o empresa</label>
        <div class="report-autocomplete" data-report-autocomplete>
          <input id="practica-bitacora" class="report-autocomplete-input" type="text"
                 placeholder="Escribe un nombre para buscar" autocomplete="off"
                 role="combobox" aria-autocomplete="list" aria-expanded="false"
                 aria-controls="practica-bitacora-opciones" required>
          <input type="hidden" name="practica">
          <div id="practica-bitacora-opciones" class="report-autocomplete-options" role="listbox" hidden>
            <c:forEach var="p" items="${practicas}">
              <button type="button" class="report-autocomplete-option" role="option"
                      data-value="${p.id}" data-label="<c:out value='#${p.id} — ${p.estudiante} (${p.empresa})'/>">
                <strong><c:out value="${p.estudiante}"/></strong>
                <span><c:out value="${p.empresa}"/> · Práctica #${p.id}</span>
              </button>
            </c:forEach>
          </div>
          <p class="report-autocomplete-empty" role="status" hidden>No hay coincidencias. Prueba con otro nombre.</p>
        </div>
      </div>
      <button type="submit" class="btn report-submit"><i class="fa-solid fa-arrow-right" aria-hidden="true"></i> Ver bitácora</button>
      </form>
    </section>
  </div>
</div>

<script>
(() => {
  const normalize = value => value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

  document.querySelectorAll('[data-report-autocomplete]').forEach(autocomplete => {
    const input = autocomplete.querySelector('.report-autocomplete-input');
    const selectedId = autocomplete.querySelector('input[type="hidden"]');
    const options = autocomplete.querySelector('.report-autocomplete-options');
    const emptyMessage = autocomplete.querySelector('.report-autocomplete-empty');
    const items = Array.from(options.querySelectorAll('.report-autocomplete-option'));
    const visibleItems = () => items.filter(item => !item.hidden);
    const close = () => {
      options.hidden = true;
      emptyMessage.hidden = true;
      input.setAttribute('aria-expanded', 'false');
    };
    const filter = () => {
      const query = normalize(input.value.trim());
      let shown = 0;

      items.forEach(item => {
        const matches = normalize(item.dataset.label).includes(query);
        item.hidden = !matches || shown >= 8;
        if (matches && shown < 8) shown++;
      });

      options.hidden = false;
      emptyMessage.hidden = shown !== 0;
      input.setAttribute('aria-expanded', 'true');
    };
    const choose = item => {
      input.value = item.dataset.label;
      selectedId.value = item.dataset.value;
      input.setCustomValidity('');
      close();
      input.focus();
    };

    input.setCustomValidity('Selecciona una opción de la lista.');
    input.addEventListener('focus', () => {
      if (!selectedId.value) filter();
    });
    input.addEventListener('input', () => {
      selectedId.value = '';
      input.setCustomValidity('Selecciona una opción de la lista.');
      filter();
    });
    input.addEventListener('keydown', event => {
      if (event.key === 'ArrowDown') {
        event.preventDefault();
        filter();
        const first = visibleItems()[0];
        if (first) first.focus();
      } else if (event.key === 'Escape') {
        close();
      }
    });

    items.forEach(item => {
      item.addEventListener('click', () => choose(item));
      item.addEventListener('keydown', event => {
        const visible = visibleItems();
        const index = visible.indexOf(item);
        if (event.key === 'ArrowDown' && visible[index + 1]) {
          event.preventDefault();
          visible[index + 1].focus();
        } else if (event.key === 'ArrowUp') {
          event.preventDefault();
          if (visible[index - 1]) visible[index - 1].focus();
          else input.focus();
        } else if (event.key === 'Escape') {
          close();
          input.focus();
        }
      });
    });

    autocomplete.addEventListener('focusout', event => {
      if (!autocomplete.contains(event.relatedTarget)) close();
    });
  });
})();
</script>

<jsp:include page="_footer.jsp"/>
