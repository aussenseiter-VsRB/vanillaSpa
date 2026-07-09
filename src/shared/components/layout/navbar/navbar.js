import { injectStyle } from '../../../js/utils/styleLoader.js';
import { getHashPath } from '../../../js/utils/url.js';

export function Navbar() {
  injectStyle('/src/shared/components/layout/navbar/navbar.css');

  const el = document.createElement('header');
  el.classList.add('navbar');

  function render() {
    const path = getHashPath();
    const isAuthRoute = ['/login', '/signup'].includes(path);
    el.style.display = isAuthRoute ? 'none' : '';
    el.innerHTML = `
      <div class="container navbar__inner">
        <a class="navbar-brand" href="/" data-link>Vanilla SPA</a>
        <nav class="navbar-nav">
          <a href="/" data-link>Home</a>
        </nav>
      </div>
    `;
  }

  render();
  window.addEventListener('route-change', render);

  return el;
}
