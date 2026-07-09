import { injectStyle } from '../../../js/utils/styleLoader.js';
import { getHashPath } from '../../../js/utils/url.js';

export function TopBar() {
  injectStyle('/src/shared/components/layout/top-bar/top-bar.css');

  const el = document.createElement('div');
  el.classList.add('top-bar');

  function render() {
    const path = getHashPath();
    const isAuthRoute = ['/login', '/signup'].includes(path);
    el.style.display = isAuthRoute ? 'none' : '';
    el.innerHTML = `
      <div class="container top-bar__inner">
        <a class="top-bar__brand" href="/" data-link>Vanilla SPA</a>
      </div>
    `;
  }

  render();
  window.addEventListener('route-change', render);

  return el;
}
