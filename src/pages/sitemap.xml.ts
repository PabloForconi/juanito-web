import type { APIRoute } from 'astro';
import { u } from '../lib/url';

/**
 * sitemap.xml para los buscadores: todas las páginas del sitio (sin la 404 ni las
 * direcciones viejas que redirigen). Sale solo de los archivos de src/pages.
 */
const paginas = Object.keys(import.meta.glob('./*.astro'))
  .map((f) => f.replace('./', '').replace('.astro', ''))
  .filter((p) => p !== '404')
  .map((p) => (p === 'index' ? '/' : `/${p}/`))
  // la home primero y el resto en orden alfabético
  .sort((a, b) => (a === '/' ? -1 : b === '/' ? 1 : a.localeCompare(b)));

export const GET: APIRoute = ({ site }) => {
  const hoy = new Date().toISOString().slice(0, 10);
  const urls = paginas
    .map((p) => {
      const loc = new URL(u(p), site).href;
      const prioridad = p === '/' ? '1.0' : '0.8';
      return `  <url><loc>${loc}</loc><lastmod>${hoy}</lastmod><priority>${prioridad}</priority></url>`;
    })
    .join('\n');
  const xml = `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls}\n</urlset>\n`;
  return new Response(xml, { headers: { 'Content-Type': 'application/xml; charset=utf-8' } });
};
