import type { APIRoute } from 'astro';
import { u } from '../lib/url';

/** Manifest: nombre e íconos cuando alguien agrega el sitio a la pantalla de inicio (Android). */
export const GET: APIRoute = () =>
  new Response(
    JSON.stringify(
      {
        name: 'Juanito Arcade Mayhem · El archivo',
        short_name: 'Juanito',
        lang: 'es',
        start_url: u('/'),
        display: 'standalone',
        background_color: '#05090d',
        theme_color: '#05090d',
        icons: [
          { src: u('/icon-192.png'), sizes: '192x192', type: 'image/png' },
          { src: u('/icon-512.png'), sizes: '512x512', type: 'image/png' },
        ],
      },
      null,
      2,
    ),
    { headers: { 'Content-Type': 'application/manifest+json' } },
  );
