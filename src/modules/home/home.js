import { injectStyle } from '../../shared/js/utils/styleLoader.js';
import { fetchData } from '../../shared/js/utils/api.js';
import { DATA_PATHS, MOBILE_BREAKPOINT } from '../../core/config.js';

export async function HomePage() {
  injectStyle('/src/modules/home/home.css');
  const container = document.createElement('div');
  container.className = 'home-page';

  try {
    const homeData = await fetchData(DATA_PATHS.HOME);
    const isMobile = window.innerWidth <= MOBILE_BREAKPOINT;

    container.innerHTML = `
      <section class="container section">
        <h1>${homeData.title || 'Welcome to Vanilla SPA'}</h1>
        <p>${homeData.description || 'Your project is ready.'}</p>
      </section>
    `;

    return container;
  } catch {
    container.innerHTML = '<div class="error container section">Failed to load page.</div>';
    return container;
  }
}
