#!/bin/bash
set -euo pipefail

# © 2025 Juan F Jauregui - HTTPS Setup para OSIRIS v1.1
# Configura Let's Encrypt + nginx reverse proxy
# Uso: ./HTTPS_SETUP.sh

set -e

echo "════════════════════════════════════════════════════════════════"
echo "         🔒 OSIRIS HTTPS Setup - Let's Encrypt + Nginx"
echo "════════════════════════════════════════════════════════════════"
echo ""

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuración
DOMAIN="${1:-osiris.local}"
EMAIL="${2:-admin@osiris.local}"
REST_API_PORT="9877"
HTTPS_PORT="443"
HTTP_PORT="80"
INSTALL_DIR="/etc/osiris"
CERT_DIR="/etc/letsencrypt/live/${DOMAIN}"

echo -e "${BLUE}Configuración:${NC}"
echo "  • Domain: $DOMAIN"
echo "  • Email: $EMAIL"
echo "  • API Port (backend): $REST_API_PORT"
echo "  • HTTPS Port: $HTTPS_PORT"
echo ""

# Función para verificar si comando existe
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Paso 1: Instalar dependencias
echo -e "${YELLOW}Paso 1: Instalando dependencias...${NC}"
if ! command_exists nginx; then
    echo "  • Instalando nginx..."
    sudo apt-get update -qq
    sudo apt-get install -y nginx certbot python3-certbot-nginx > /dev/null 2>&1
fi

if ! command_exists certbot; then
    echo "  • Instalando certbot..."
    sudo apt-get install -y certbot python3-certbot-nginx > /dev/null 2>&1
fi

echo -e "${GREEN}✅ Dependencias instaladas${NC}"
echo ""

# Paso 2: Crear configuración de nginx
echo -e "${YELLOW}Paso 2: Configurando nginx...${NC}"

# Crear directorio de configuración
sudo mkdir -p $INSTALL_DIR
sudo mkdir -p /var/www/html

# Crear archivo de configuración nginx
sudo tee /etc/nginx/sites-available/$DOMAIN > /dev/null <<EOF
# OSIRIS REST API - HTTPS Configuration
# © 2025 Juan F Jauregui

# Redirigir HTTP a HTTPS
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN;
    return 301 https://\$server_name\$request_uri;
}

# HTTPS - Main server block
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name $DOMAIN;

    # SSL certificates (Let's Encrypt)
    ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;

    # SSL Configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;

    # Security Headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Logging
    access_log /var/log/nginx/osiris_access.log;
    error_log /var/log/nginx/osiris_error.log;

    # Proxy settings
    client_max_body_size 50M;
    proxy_connect_timeout 60s;
    proxy_send_timeout 60s;
    proxy_read_timeout 60s;

    # OSIRIS REST API Proxy
    location / {
        proxy_pass http://localhost:$REST_API_PORT;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_redirect off;

        # WebSocket support (para futuro)
        proxy_buffering off;
    }

    # Health check endpoint
    location /health {
        access_log off;
        proxy_pass http://localhost:$REST_API_PORT;
    }
}
EOF

# Habilitar sitio
if [ ! -L /etc/nginx/sites-enabled/$DOMAIN ]; then
    sudo ln -s /etc/nginx/sites-available/$DOMAIN /etc/nginx/sites-enabled/$DOMAIN
fi

# Remover default site si existe
sudo rm -f /etc/nginx/sites-enabled/default

# Verificar sintaxis
echo "  • Verificando sintaxis de nginx..."
sudo nginx -t > /dev/null 2>&1

echo -e "${GREEN}✅ Nginx configurado${NC}"
echo ""

# Paso 3: Obtener certificados Let's Encrypt
echo -e "${YELLOW}Paso 3: Obteniendo certificados Let's Encrypt...${NC}"

if [ ! -d "$CERT_DIR" ]; then
    echo "  • Requestando certificado para $DOMAIN..."
    sudo certbot certonly --standalone \
        -d $DOMAIN \
        --email $EMAIL \
        --agree-tos \
        --non-interactive \
        --quiet
else
    echo "  • Certificado ya existe para $DOMAIN"
fi

echo -e "${GREEN}✅ Certificados obtenidos${NC}"
echo ""

# Paso 4: Iniciar/recargar nginx
echo -e "${YELLOW}Paso 4: Iniciando nginx...${NC}"
sudo systemctl enable nginx > /dev/null 2>&1
sudo systemctl restart nginx

echo -e "${GREEN}✅ Nginx iniciado${NC}"
echo ""

# Paso 5: Configurar renovación automática
echo -e "${YELLOW}Paso 5: Configurando renovación automática de certificados...${NC}"

# Crear script de renovación
sudo tee /etc/osiris/renew-certs.sh > /dev/null <<'EOF2'
#!/bin/bash
certbot renew --quiet
systemctl reload nginx
EOF2

sudo chmod +x /etc/osiris/renew-certs.sh

# Agregar a crontab (ejecutar diariamente a las 3 AM)
(crontab -l 2>/dev/null | grep -v renew-certs.sh; echo "0 3 * * * /etc/osiris/renew-certs.sh") | crontab - 2>/dev/null || true

echo -e "${GREEN}✅ Renovación automática configurada${NC}"
echo ""

# Resumen final
echo "════════════════════════════════════════════════════════════════"
echo -e "${GREEN}                    ✅ SETUP COMPLETADO${NC}"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "📊 Resumen:"
echo "  • Domain: https://$DOMAIN"
echo "  • SSL Certificate: $CERT_DIR/fullchain.pem"
echo "  • API Backend: http://localhost:$REST_API_PORT"
echo "  • Nginx: Activo y configurado"
echo "  • Auto-renewal: Habilitada (diariamente a las 3 AM)"
echo ""
echo "🔗 Endpoints:"
echo "  • HTTPS:  https://$DOMAIN (reverse proxy)"
echo "  • HTTP:   http://$DOMAIN (redirige a HTTPS)"
echo "  • Health: https://$DOMAIN/health"
echo ""
echo "📝 Archivos de configuración:"
echo "  • Nginx config: /etc/nginx/sites-available/$DOMAIN"
echo "  • Certs: /etc/letsencrypt/live/$DOMAIN/"
echo "  • Logs: /var/log/nginx/"
echo ""
echo "🔄 Comandos útiles:"
echo "  • Ver logs: tail -f /var/log/nginx/osiris_error.log"
echo "  • Recargar nginx: sudo systemctl reload nginx"
echo "  • Verificar cert: certbot certificates"
echo "  • Renovar manualmente: sudo certbot renew"
echo ""

