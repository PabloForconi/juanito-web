// @ts-check
import { defineConfig } from 'astro/config';

// En GitHub Pages el sitio vive en https://pabloforconi.github.io/juanito-web/.
// El workflow de deploy define SITE_URL y BASE_PATH; en local queda en la raíz
// (http://localhost:4321/). Cuando haya dominio propio, BASE_PATH pasa a "/".
const base = process.env.BASE_PATH ?? '/';
// Astro no le suma el base path al destino de las redirecciones: se lo sumamos acá
/** @param {string} ruta */
const ir = (ruta) => `${base.replace(/\/$/, '')}${ruta}`;

export default defineConfig({
  site: process.env.SITE_URL ?? 'http://localhost:4321',
  base,
  trailingSlash: 'always',
  // direcciones viejas (12/2026 se renombraron para que coincidan con el menú).
  // En el hosting además hay un 301 en el .htaccess (scripts/deploy.sh).
  redirects: {
    '/musica/': ir('/soundtrack/'),
    '/juego-de-mesa/': ir('/blockits/'),
    '/pirateria/': ir('/piratas/'),
    '/conseguilo/': ir('/jugalo/'),
  },
  i18n: {
    defaultLocale: 'es',
    locales: ['es'], // a futuro: ['es', 'en']
  },
});
