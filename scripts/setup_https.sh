
#!/bin/bash

set -e

# Configuración
SERVER_NAME=184.193.205.253
CERT_ORGANIZATION="MiCertificado"

echo "=== Configuración HTTPS para Apache ==="

# 1. Generar certificado autofirmado si no existe
if [ ! -f /etc/ssl/certs/wordpress.crt ] || [ ! -f /etc/ssl/private/wordpress.key ]; then

    echo "Generando certificado autofirmado..."

    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/wordpress.key \
    -out /etc/ssl/certs/wordpress.crt \
    -subj "/C=ES/O=$CERT_ORGANIZATION/CN=$SERVER_NAME" \
    -addext "subjectAltName=IP:$SERVER_NAME"

    chmod 600 /etc/ssl/private/wordpress.key

else
    echo "El certificado ya existe. No se genera uno nuevo."
fi

# 2. Configurar el host virtual HTTPS
cp conf/default-ssl.conf /etc/apache2/sites-available/default-ssl.conf

sed -i "s/ServerName.*/ServerName $SERVER_NAME/" /etc/apache2/sites-available/default-ssl.conf

# 3. Activar redirección HTTP a HTTPS
sed -i "/DocumentRoot/a\\    Redirect permanent / https://$SERVER_NAME/" /etc/apache2/sites-available/000-default.conf

# 4. Activar módulo SSL y sitio HTTPS
a2enmod ssl
a2ensite default-ssl

# 5. Comprobar configuración
apache2ctl configtest

# 6. Recargar Apache
systemctl reload apache2

echo "=== HTTPS configurado correctamente ==="
echo "Accede a: https://$SERVER_NAME"

