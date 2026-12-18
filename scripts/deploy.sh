#!/usr/bin/env bash
# Publica la web en https://juanitoarcade.ar (hosting GreenGeeks de Game Ever, dominio adicional): `npm run deploy`.
# La carpeta del sitio es ~/public_html/juanitoarcade.ar. Nada más del hosting se toca: el resto de public_html es de
# gameeverstudio.com, de sus juegos y de livobaires.com. Acceso con la llave ~/.ssh/gameever_greengeeks, nunca con contraseña.
set -euo pipefail
cd "$(dirname "$0")/.."

KEY="$HOME/.ssh/gameever_greengeeks"
HOST="gameever@96.127.129.50"
IP="96.127.129.50"
DOM="juanitoarcade.ar"
DIR="public_html/juanitoarcade.ar"
ssh_() { ssh -i "$KEY" -o IdentitiesOnly=yes -o BatchMode=yes "$HOST" "$@" 2>&1 | grep -v -e post-quantum -e "store now" -e upgraded -e ttyname || true; }

# Con certificado válido se fuerza https; mientras no lo haya, la web anda por http.
if curl -sf -o /dev/null --max-time 15 --resolve "$DOM:443:$IP" "https://$DOM/"; then ESQ=https; else ESQ=http; fi
echo "== Build ($ESQ)"
rm -rf dist
MSYS_NO_PATHCONV=1 SITE_URL="https://$DOM" BASE_PATH=/ npm run build
grep -q 'name="robots" content="noindex"' dist/index.html && { echo "El build tiene noindex" >&2; exit 1; }

FORZAR=""
[ "$ESQ" = https ] && FORZAR='RewriteCond %{HTTPS} !=on
RewriteRule ^(.*)$ https://juanitoarcade.ar/$1 [R=301,L,NE]'
cat > dist/.htaccess <<EOF
# Generado por scripts/deploy.sh
ErrorDocument 404 /404.html
<IfModule mod_rewrite.c>
RewriteEngine On
# Una sola dirección: sin www y sin el subdominio de gameeverstudio.com
RewriteCond %{HTTP_HOST} !^juanitoarcade\.ar$ [NC]
RewriteRule ^(.*)$ $ESQ://juanitoarcade.ar/\$1 [R=301,L,NE]
$FORZAR
# Direcciones viejas de las páginas (se renombraron en 12/2026)
RewriteRule ^musica/?$ $ESQ://juanitoarcade.ar/soundtrack/ [R=301,L]
RewriteRule ^juego-de-mesa/?$ $ESQ://juanitoarcade.ar/blockits/ [R=301,L]
RewriteRule ^pirateria/?$ $ESQ://juanitoarcade.ar/piratas/ [R=301,L]
RewriteRule ^conseguilo/?$ $ESQ://juanitoarcade.ar/jugalo/ [R=301,L]
</IfModule>
<IfModule mod_mime.c>
AddType audio/ogg .opus
AddType application/manifest+json .webmanifest
</IfModule>
<IfModule mod_expires.c>
ExpiresActive On
ExpiresByType text/css "access plus 1 year"
ExpiresByType application/javascript "access plus 1 year"
ExpiresByType text/javascript "access plus 1 year"
ExpiresByType image/webp "access plus 1 year"
ExpiresByType font/woff2 "access plus 1 year"
# archivos de public/ sin huella en el nombre (og.jpg, íconos): una semana
ExpiresByType image/png "access plus 1 week"
ExpiresByType image/jpeg "access plus 1 week"
ExpiresByType image/x-icon "access plus 1 week"
</IfModule>
<IfModule mod_headers.c>
# Los demás encabezados de seguridad (HSTS, X-Frame-Options, nosniff) los pone el hosting
# Al salir hacia otro sitio, solo se pasa el dominio, no la dirección completa
Header always set Referrer-Policy "strict-origin-when-cross-origin"
# Permisos que el sitio nunca usa (los videos de YouTube y TikTok no los necesitan)
Header always set Permissions-Policy "camera=(), microphone=(), geolocation=(), payment=(), usb=()"
</IfModule>
EOF

echo "== Subida"
(cd dist && tar -cf - .) | ssh_ "set -e; rm -rf ~/ja-nuevo ~/ja-viejo; mkdir ~/ja-nuevo ~/ja-viejo; tar -xf - -C ~/ja-nuevo
cd ~/ja-nuevo; find . -type d -exec chmod 755 {} + ; find . -type f -exec chmod 644 {} +
# Se reemplaza el contenido, no la carpeta: la carpeta la creó cPanel con el grupo del servidor web.
cd ~/$DIR
for p in \$(ls -A); do case \$p in cgi-bin|.well-known) ;; *) mv \$p ~/ja-viejo/ ;; esac; done
for p in \$(ls -A ~/ja-nuevo); do mv ~/ja-nuevo/\$p ./; done
rm -rf ~/ja-nuevo ~/ja-viejo
echo listo"

echo "== Revisión"
for p in "" el-juego/ historia/ prensa/ videos/ galeria/ blockits/ piratas/ creditos/ jugalo/ soundtrack/ og.jpg robots.txt sitemap.xml site.webmanifest favicon.ico apple-touch-icon.png googlee5eacfe2a80cd475.html no-existe/; do
  printf '%s /%s\n' "$(curl -s -o /dev/null -w '%{http_code}' --resolve "$DOM:80:$IP" --resolve "$DOM:443:$IP" "$ESQ://$DOM/$p")" "$p"
done
# la versión ya no se ve en el pie (va el crédito): se lee del atributo data-version
curl -s --resolve "$DOM:80:$IP" --resolve "$DOM:443:$IP" "$ESQ://$DOM/" | grep -o 'data-version="[0-9.]*"' | head -1
