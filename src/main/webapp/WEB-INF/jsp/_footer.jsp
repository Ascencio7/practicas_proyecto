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
      <span class="footer-admin-note"><i class="fa-solid fa-shield-halved" aria-hidden="true"></i> Plataforma administrativa</span>
    </div>
  </div>
</footer>
<script>
(() => {
  if (window.__practicasNavigationReady) return;
  window.__practicasNavigationReady = true;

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

      const nextNavbar = nextDocument.querySelector('.navbar');
      const currentNavbar = document.querySelector('.navbar');
      if (nextNavbar && currentNavbar) currentNavbar.replaceWith(nextNavbar);

      currentMain.replaceWith(nextMain);
      document.title = nextDocument.title;

      const handlerNames = new Set();
      nextMain.querySelectorAll(
        '[onclick], [onchange], [oninput], [onsubmit], [onkeydown], [onkeyup], [onfocus], [onblur]'
      ).forEach(element => {
        for (const attribute of element.attributes) {
          if (!/^on/i.test(attribute.name)) continue;
          for (const match of attribute.value.matchAll(/\b([A-Za-z_$][\w$]*)\s*\(/g)) {
            handlerNames.add(match[1]);
          }
        }
      });

      nextMain.querySelectorAll('script:not([src])').forEach(script => {
        const source = script.textContent;
        const declared = Array.from(source.matchAll(/\bfunction\s+([A-Za-z_$][\w$]*)\s*\(/g))
          .map(match => match[1])
          .filter(name => handlerNames.has(name));
        if (source.trim()) {
          const exports = declared.length
            ? `return { ${declared.join(', ')} };`
            : '';
          const functions = new Function(`${source}\n${exports}`)();
          if (functions) Object.assign(window, functions);
        }
        script.remove();
      });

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
    if (url.origin !== window.location.origin || url.pathname === window.location.pathname
        && url.search === window.location.search) return;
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
    if (!link || link.target || link.hasAttribute('download')) return;
    const url = new URL(link.href, window.location.href);
    if (url.origin !== window.location.origin
        || url.pathname === window.location.pathname && url.search === window.location.search
        || url.searchParams.get('formato') === 'pdf'
        || ['eliminar', 'restaurar', 'salir'].includes(url.searchParams.get('accion'))) return;
    loadPage(url.href).catch(error => {
      console.debug('No se pudo anticipar la carga de navegación.', error);
    });
  });

  document.addEventListener('click', event => {
    if (event.defaultPrevented || event.button !== 0
        || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;

    const link = event.target.closest('a[href]');
    if (!link || link.target || link.hasAttribute('download')
        || link.getAttribute('href').startsWith('#')) return;

    const url = new URL(link.href, window.location.href);
    if (url.origin !== window.location.origin || url.pathname === window.location.pathname
        && url.search === window.location.search) return;

    if (url.searchParams.get('formato') === 'pdf'
        || ['eliminar', 'restaurar', 'salir'].includes(url.searchParams.get('accion'))) return;

    event.preventDefault();
    navigate(url.href);
  });

  window.addEventListener('popstate', () => navigate(window.location.href, false));
})();
</script>
</body>
</html>