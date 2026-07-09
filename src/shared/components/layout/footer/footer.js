import { injectStyle } from '../../../js/utils/styleLoader.js';
import { getHashPath } from '../../../js/utils/url.js';

export async function Footer() {
  injectStyle('/src/shared/components/layout/footer/footer.css');

  const el = document.createElement('footer');
  el.classList.add('footer');
  el.innerHTML = `
    <div class="container footer__inner">
      <p class="footer__copy">&copy; ${new Date().getFullYear()} Vanilla SPA</p>
    </div>
  `;

  function syncVisibility() {
    const path = getHashPath();
    el.style.display = ['/login', '/signup'].includes(path) ? 'none' : '';
  }

  syncVisibility();
  window.addEventListener('route-change', syncVisibility);

  return el;
}
