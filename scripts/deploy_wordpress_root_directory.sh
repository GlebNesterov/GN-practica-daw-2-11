
#!/bin/bash

echo "=================================="
echo " COMPROBANDO INSTALACIÓN WORDPRESS"
echo "=================================="

# Comprobar si WordPress ya está instalado
if [ -f /var/www/html/wp-config.php ]; then
    echo "WordPress ya está instalado."
    echo "No se realizará una nueva instalación."
    exit 0
fi

# Comprobar si ya existen archivos de WordPress
if [ -f /var/www/html/wp-load.php ] && [ -f /var/www/html/wp-settings.php ]; then
    echo "WordPress ya está copiado en /var/www/html."
    echo "No se volverán a copiar los archivos."
    echo "La configuración de WordPress está pendiente."
    exit 0
fi

echo "=================================="
echo " DESCARGANDO WORDPRESS"
echo "=================================="

cd /tmp || exit 1

wget -O latest.tar.gz https://wordpress.org/latest.tar.gz || exit 1

echo "=================================="
echo " DESCOMPRIMIENDO WORDPRESS"
echo "=================================="

tar -xzvf latest.tar.gz || exit 1

echo "=================================="
echo " COPIANDO A /var/www/html"
echo "=================================="

mkdir -p /var/www/html

cp -r /tmp/wordpress/. /var/www/html/ || exit 1

echo "=================================="
echo " CONFIGURANDO PERMISOS"
echo "=================================="

chown -R www-data:www-data /var/www/html

find /var/www/html -type d -exec chmod 755 {} \;
find /var/www/html -type f -exec chmod 644 {} \;

echo "=================================="
echo " CONTENIDO DE /var/www/html"
echo "=================================="

ls -l /var/www/html

echo "=================================="
echo " COMPROBANDO wp-config.php"
echo "=================================="

if [ -f /var/www/html/wp-config.php ]; then
    echo "wp-config.php existe."
else
    echo "wp-config.php todavía no existe."
    echo "Se creará durante la configuración de WordPress."
fi

echo "=================================="
echo " PROCESO FINALIZADO"
echo "=================================="

