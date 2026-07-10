import { getHashPath } from '../src/shared/js/utils/url.js';
import { HomePage } from '../src/modules/home/home.js';

let previousPath = getHashPath();
let isRouting = false;

const protectedRoutes = new Set([]);

const routes = {
  '/': HomePage,
};

function resolvePage(path) {
  return routes[path] ?? null;
}

export async function router() {
  if (isRouting) return;
  isRouting = true;

  try {
    const path = getHashPath();
    const Page = resolvePage(path);

    let main = document.querySelector('#main');
    if (!main) {
      await new Promise(resolve => {
        const observer = new MutationObserver(() => {
          main = document.querySelector('#main');
          if (main) { observer.disconnect(); resolve(); }
        });
        observer.observe(document.body, { childList: true, subtree: true });
      });
    }

    window.__routeTransition = { from: previousPath, to: path };

    if (protectedRoutes.has(path)) {
      main.innerHTML = '';
      previousPath = path;
      return;
    }

    main.innerHTML = '';
    if (Page) {
      main.appendChild(await Page());
    } else {
      main.innerHTML = '<div class="not-found">Page not found.</div>';
    }

    previousPath = path;
    window.dispatchEvent(new CustomEvent('route-change'));
  } finally {
    isRouting = false;
  }
}
