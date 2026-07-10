import { injectStyle } from '../../shared/js/utils/styleLoader.js';
import { fetchData } from '../../shared/js/utils/api.js';
import { DATA_PATHS } from '../../../core/config.js';

export async function HomePage() {
  injectStyle('/src/modules/home/home.css');
  const container = document.createElement('div');
  container.className = 'home-page';

  try {
    const data = await fetchData(DATA_PATHS.HOME);
    container.innerHTML = `
      <section class="container section">
        <h1>${data.title || 'Home'}</h1>
        <p>${data.description || ''}</p>
      </section>
    `;
    return container;
  } catch {
    container.innerHTML = '<div class="error container section">Failed to load page.</div>';
    return container;
  }
}
