# Práctica 2.4 · Despliegue automatizado de WordPress en AWS EC2

Despliegue de WordPress en una instancia EC2 (Ubuntu Server 24.04 LTS) con scripts, HTTPS con certificado autofirmado y, en la Parte B, réplica en la instancia de un compañero.

> **Estado:** trabajo en curso. Cada apartado sigue la tabla de capturas del enunciado. Lo marcado como *pendiente* se irá completando.

## Índice y estado

| Paso | Capturas requeridas | Estado |
|---|---|---|
| [Preparación](#preparación) | Instancia, grupo de seguridad e IP elástica asociada | Hecho |
| [A3](#a3-https-con-certificado-autofirmado) | `openssl s_client` con el SAN de la IP, certificado en el navegador, `curl -I http://IP` con la redirección 301 | Hecho |
| [A4, A5](#a4-a5-despliegue-de-wordpress) | `ls -l` de `/var/www/html` y de `wp-config.php`; segunda ejecución sin errores | Hecho |
| [A6](#a6-seguridad-con-htaccess) | `curl -I` sobre `wp-config.php` con el 403; 403 en `wp-login.php` desde otra IP | Pendiente |
| [A7](#a7-instalación-y-contenido) | Entrada con enlace permanente | Pendiente |
| [B1, B2](#b1-y-b2-backup-y-restauración) | Salida de `backup_wordpress.sh` y de `restore_wordpress.sh` | Pendiente |
| [B3](#b3-réplica-cruzada) | `https://IP_COMPAÑERO` con el contenido y salida de `grep -c` | Pendiente |
| [B4](#b4-preguntas) | Respuestas a las 6 preguntas | Pendiente |

## Preparación

- Instancia EC2 `GN-practica-2-4` con Ubuntu Server 24.04 LTS.
- Grupo de seguridad con los puertos 22 (SSH), 80 (HTTP) y 443 (HTTPS) abiertos.
- IP elástica asociada a la instancia: `184.193.205.253`. Es la dirección del sitio y la que lleva el certificado.

**Instancia**

![Resumen de la instancia](capturas/00-preparacion-instancia.png)

**Reglas del grupo de seguridad**

![Reglas de entrada del grupo de seguridad](capturas/01-preparacion-grupo-seguridad.png)

**IP elástica**

![IP elástica asociada](capturas/02-preparacion-ip-elastica.png)

## A3. HTTPS con certificado autofirmado

No hay dominio, así que `setup_https.sh` genera con OpenSSL un certificado autofirmado cuyo `subjectAltName` lleva la IP elástica (los navegadores validan el SAN, no el CN). Después activa el módulo `ssl` y el sitio `default-ssl`, comprueba la sintaxis con `apache2ctl configtest` y redirige HTTP a HTTPS.

**Certificado y SAN con la IP elástica** (leído con `openssl x509` sobre el fichero del certificado)

![Salida de openssl x509 con el SAN](capturas/03-A3-openssl-certificado-san.png)

**Redirección 301 de HTTP a HTTPS**

![curl -I a http con respuesta 301](capturas/04-A3-curl-redireccion-301.png)

**Certificado en el navegador:**
Salida de `openssl s_client -connect IP:443` con el SAN (la captura actual usa `openssl x509` sobre el fichero).
![Certificado en el navegador](capturas/certificadoEnNavegador.png)

## A4, A5. Despliegue de WordPress

### A4. WordPress en `/var/www/html`

`deploy_wordpress_root_directory.sh` descarga WordPress, crea la base de datos y el usuario, genera `wp-config.php` con `sed`, renueva las security keys, copia los `.htaccess`, ajusta propietario y permisos y reinicia Apache.

**Contenido de `/var/www/html`**

![ls -a en /var/www/html](capturas/05-A4-ls-var-www-html.png)

**Primera ejecución: listado y comprobación de `wp-config.php`**

![Primera ejecución del script](capturas/06-A4-primera-ejecucion-ls-wp-config.png)

**Segunda ejecución: el script detecta la instalación y no la repite**

![Segunda ejecución del script](capturas/07-A4-segunda-ejecucion.png)

#### ¿Por qué hace falta `tr '\n' ' '` con las security keys?

La API de WordPress devuelve las claves en varias líneas, una por `define(...)`. El comando `a` de `sed` recibe el texto en una sola orden, y un salto de línea sin escapar la termina antes de tiempo, de modo que el resto se interpretaría como órdenes sueltas y el comando fallaría. Con `tr '\n' ' '` las claves quedan en una sola línea y `sed` las inserta de una vez. Además, `tr / _` evita que una `/` dentro de las claves se confunda con un separador de `sed`.

### A5. WordPress en su propio directorio

No se ha usado este modo: el despliegue se hizo en la raíz (A4). El script
`scripts/deploy_wordpress_own_directory.sh` está en el repositorio.

## A6. Seguridad con `.htaccess`

**Pendiente:**
- `curl -I` sobre `wp-config.php` con la respuesta 403.
- Captura del 403 en `wp-login.php` desde otra IP (por ejemplo, desde el móvil con datos móviles).

## A7. Instalación y contenido

**Pendiente:** captura de una entrada con enlace permanente.

## B1 y B2. Backup y restauración

**Pendiente:**
- Salida de `backup_wordpress.sh` en la instancia de origen.
- Salida de `restore_wordpress.sh` en la instancia del compañero.

## B3. Réplica cruzada

**Pendiente:**
- Captura de `https://IP_COMPAÑERO` con mi contenido.
- Salida de `curl -sk https://IP_COMPAÑERO/ | grep -c MI_IP` (debe dar 0).

## B4. Preguntas

**Pendiente:** respuestas a las 6 preguntas del enunciado.

## Seguridad del repositorio

- El archivo `scripts/.env` contiene contraseñas y **no se sube**: está en `.gitignore`. En el repositorio solo hay `scripts/.env.example` con valores de ejemplo.
- Los paquetes de copia (`*.tar.gz`, `*.sql`) tampoco se suben.

## Licencia y referencias

Práctica adaptada de la «Práctica 1.6: Instalación de WordPress en AWS EC2» de José Juan Sánchez Hernández (<https://josejuansanchez.org/iaw/practica-01-06/>), con licencia CC BY-NC-SA 4.0.
