import { router } from './router.js';
import { initTheme } from './theme.js';
import { navigateTo, getHashPath } from '../src/shared/js/utils/url.js';
import { Navbar } from '../src/shared/components/layout/navbar/navbar.js';
import { Footer } from '../src/shared/components/layout/footer/footer.js';
import { TopBar } from '../src/shared/components/layout/top-bar/top-bar.js';
import { BottomBar } from '../src/shared/components/layout/bottom-bar/bottom-bar.js';

async function init() {
  const intendedHash = window.location.hash;

  initTheme();

  document.querySelector('#navbar').appendChild(await Navbar());
  document.querySelector('#top-bar').appendChild(await TopBar());
  document.querySelector('#bottom-bar').appendChild(await BottomBar());
  document.querySelector('#footer').appendChild(await Footer());

  document.addEventListener('click', (e) => {
    const link = e.target.closest('a[data-link]');
    if (!link) return;
    e.preventDefault();
    navigateTo(link.getAttribute('href'));
  });

  window.addEventListener('hashchange', router);

  if (!intendedHash || intendedHash === '#') {
    history.replaceState(null, '', '#/');
  } else {
    history.replaceState(null, '', intendedHash);
  }

  router();
}

init();
