</main>
<footer class="footer-institucional">
  <div class="footer-content">
    <div class="footer-main">
      <span class="footer-mark" aria-hidden="true">
        <i class="fa-solid fa-graduation-cap"></i>
      </span>
      <div class="footer-description">
        <strong>Sistema de Practicas Profesionales</strong>
        <p>Gestion y seguimiento administrativo de practicas.</p>
      </div>
    </div>
    <div class="footer-institution">
      <span class="footer-institution-label">Institucion</span>
      <strong>ITCA-FEPADE</strong>
    </div>
    <div class="footer-bottom">
      <span>&copy; <%= java.time.Year.now() %> ITCA-FEPADE. Todos los derechos reservados.</span>
      <span class="footer-admin-note"></span>
    </div>
  </div>
</footer>
<script>
(() => {
  if (window.__practicasNavigationReady) return;
  window.__practicasNavigationReady = true;

  window.addEventListener('pageshow', function (event) {
    if (event.persisted) {
      console.log('[bfcache] Página restaurada, recargando para reinicializar scripts...');
      window.location.reload();
    }
  });

  const prefetchedPages = new Map();
  const cacheTtl = 4000;
  const maxCachedPages = 6;

  const loadPage = url => {
    const cached = prefetchedPages.get(url);
    if (cached && Date.now() - cached.createdAt < cacheTtl) return cached.promise;
    if (cached) prefetchedPages.delete(url);

    const promise = fetch(url, {
      headers: { 'X-Requested-With': 'XMLHttpRequest' }
    }).then(async response => {
      if (!response.ok) throw new Error(`Navigation failed: ${response.status}`);
      return { html: await response.text(), finalUrl: response.url };
    }).catch(error => {
      prefetchedPages.delete(url);
      throw error;
    });

    prefetchedPages.set(url, { createdAt: Date.now(), promise });
    if (prefetchedPages.size > maxCachedPages) {
      prefetchedPages.delete(prefetchedPages.keys().next().value);
    }
    return promise;
  };

  const ejecutarScript = (script) => {
    const source = script.textContent || '';
    if (!source.trim()) {
      script.remove();
      return;
    }

    const declaradas = Array.from(
      source.matchAll(/\bfunction\s+([A-Za-z_$][\w$]*)\s*\(/g)
    ).map(m => m[1]);

    try {
      const exports = declaradas.length ? `return { ${declaradas.join(', ')} };` : '';
      const fn = new Function(`"use strict";\n${source}\n${exports};`);
      const funciones = fn();
      if (funciones) {
        Object.keys(funciones).forEach(name => {
          if (typeof funciones[name] === 'function') {
            window[name] = funciones[name];
          }
        });
      }
    } catch (err) {
      console.error('Error al ejecutar script de la página:', err);
      try { new Function(source)(); } catch (_) { /* silencioso */ }
    }

    script.remove();
  };

  const navigate = async (url, addHistory = true) => {
    try {
      const { html, finalUrl } = await loadPage(url);
      const nextDocument = new DOMParser().parseFromString(html, 'text/html');
      if (nextDocument.querySelector('.login-wrapper') || /\/login(?:\?|$)/.test(finalUrl)) {
        window.location.assign(finalUrl);
        return;
      }

      const currentMain = document.querySelector('main.container');
      const nextMain = nextDocument.querySelector('main.container');
      if (!currentMain || !nextMain) {
        window.location.assign(url);
        return;
      }

      const inlineScripts = Array.from(nextMain.querySelectorAll('script:not([src])'));
      const todasLasFunciones = new Set();

      inlineScripts.forEach(script => {
        const source = script.textContent || '';
        for (const m of source.matchAll(/\bfunction\s+([A-Za-z_$][\w$]*)\s*\(/g)) {
          todasLasFunciones.add(m[1]);
        }
      });

      todasLasFunciones.forEach(name => {
        window[name] = function () {
          console.warn(`[${name}] llamado antes de ser inicializado.`);
        };
      });

      // Reemplazar navbar y main
      const nextNavbar = nextDocument.querySelector('.navbar');
      const currentNavbar = document.querySelector('.navbar');
      if (nextNavbar && currentNavbar) currentNavbar.replaceWith(nextNavbar);

      
      currentMain.querySelectorAll('script:not([src])').forEach(s => s.remove());

      currentMain.replaceWith(nextMain);
      document.title = nextDocument.title;

      // Ejecutar scripts (ya con los stubs en su lugar)
      inlineScripts.forEach(ejecutarScript);

      if (addHistory) history.pushState({}, '', url);
      window.scrollTo(0, 0);
    } catch (error) {
      console.error('No se pudo navegar sin recargar la página.', error);
      window.location.assign(url);
    }
  };

  let prefetchTimer;
  document.addEventListener('pointerover', event => {
    const link = event.target.closest('.navbar a[href]');
    if (!link || link.contains(event.relatedTarget) || link.target || link.hasAttribute('download')) return;
    const url = new URL(link.href, window.location.href);
    if (url.origin !== window.location.origin || (url.pathname === window.location.pathname
        && url.search === window.location.search)) return;
    if (url.searchParams.get('formato') === 'pdf'
        || ['eliminar', 'restaurar', 'salir'].includes(url.searchParams.get('accion'))) return;

    window.clearTimeout(prefetchTimer);
    prefetchTimer = window.setTimeout(() => {
      loadPage(url.href).catch(error => {
        console.debug('No se pudo anticipar la carga de navegación.', error);
      });
    }, 80);
  });

  document.addEventListener('pointerout', event => {
    if (event.target.closest('.navbar a[href]')) window.clearTimeout(prefetchTimer);
  });

  document.addEventListener('focusin', event => {
    const link = event.target.closest('.navbar a[href]');
    if (!link) return;
    const url = new URL(link.href, window.location.href);
    if (url.origin !== window.location.origin) return;
    if (url.searchParams.get('formato') === 'pdf'
        || ['eliminar', 'restaurar', 'salir'].includes(url.searchParams.get('accion'))) return;
    loadPage(url.href).catch(() => {});
  }, true);

  // Interceptar clics en links del navbar para navegación SPA
  document.addEventListener('click', event => {
    const link = event.target.closest('.navbar a[href]');
    if (!link) return;
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.button !== 0) return;
    if (link.target && link.target !== '_self') return;
    if (link.hasAttribute('download')) return;

    const url = new URL(link.href, window.location.href);
    if (url.origin !== window.location.origin) return;
    if (url.searchParams.get('formato') === 'pdf') return;
    if (['eliminar', 'restaurar', 'salir'].includes(url.searchParams.get('accion'))) return;
    if (url.pathname === window.location.pathname && url.search === window.location.search) return;

    event.preventDefault();
    navigate(url.href);
  });

  window.addEventListener('popstate', () => {
    navigate(window.location.href, false);
  });
})();
</script>
</body>
</html>