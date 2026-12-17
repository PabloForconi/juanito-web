import type { APIRoute } from 'astro';
import { u } from '../lib/url';

/**
 * robots.txt: en juanitoarcade.ar deja indexar todo y avisa dónde está el sitemap.
 * La vista previa de GitHub Pages no se indexa (además lleva noindex en cada página).
 */
export const GET: APIRoute = ({ site }) => {
  const vistaPrevia = site?.hostname.endsWith('github.io') ?? false;
  const txt = vistaPrevia
    ? 'User-agent: *\nDisallow: /\n'
    : `User-agent: *\nAllow: /\n\nSitemap: ${new URL(u('/sitemap.xml'), site).href}\n`;
  return new Response(txt, { headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
};
