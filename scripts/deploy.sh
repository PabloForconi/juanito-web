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
</IfModule>
<IfModule mod_mime.c>
AddType audio/ogg .opus
</IfModule>
<IfModule mod_expires.c>
ExpiresActive On
ExpiresByType text/css "access plus 1 year"
ExpiresByType application/javascript "access plus 1 year"
ExpiresByType text/javascript "access plus 1 year"
ExpiresByType image/webp "access plus 1 year"
ExpiresByType font/woff2 "access plus 1 year"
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
for p in "" el-juego/ historia/ prensa/ videos/ galeria/ juego-de-mesa/ pirateria/ creditos/ conseguilo/ musica/ og.jpg no-existe/; do
  printf '%s /%s\n' "$(curl -s -o /dev/null -w '%{http_code}' --resolve "$DOM:80:$IP" --resolve "$DOM:443:$IP" "$ESQ://$DOM/$p")" "$p"
done
curl -s --resolve "$DOM:80:$IP" --resolve "$DOM:443:$IP" "$ESQ://$DOM/" | grep -o 'Versión [0-9.]*' | head -1
