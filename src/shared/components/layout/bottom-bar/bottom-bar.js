import { injectStyle } from '../../../js/utils/styleLoader.js';
import { getHashPath } from '../../../js/utils/url.js';

export function BottomBar() {
  injectStyle('/src/shared/components/layout/bottom-bar/bottom-bar.css');

  const el = document.createElement('nav');
  el.classList.add('bottom-bar');

  function render() {
    const path = getHashPath();
    const isAuthRoute = ['/login', '/signup'].includes(path);
    el.style.display = isAuthRoute ? 'none' : '';

    const tabs = [
      { href: '/', icon: 'house', label: 'Home' },
    ];

    el.innerHTML = `
      <div class="bottom-bar__inner">
        ${tabs.map(t => `
          <a href="${t.href}" data-link class="bottom-bar__tab ${path === t.href ? 'active' : ''}">
            <i class="bi bi-${t.icon}"></i>
            <span>${t.label}</span>
          </a>
        `).join('')}
      </div>
    `;
  }

  render();
  window.addEventListener('route-change', render);

  return el;
}
