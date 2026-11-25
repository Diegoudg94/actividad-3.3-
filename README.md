# Inventario Web

Aplicación Laravel 13 para consultar, agregar, editar y eliminar productos. Usa PHP 8.3 o superior, Blade, Eloquent, SQLite y Bootstrap 5 por CDN. No requiere Node.js ni servicios de base de datos externos.

## Ejecución local

Se necesita PHP con `pdo_sqlite` y Composer 2. Desde la carpeta del proyecto:

```bash
composer install
cp .env.example .env
php artisan key:generate
mkdir -p database
touch database/database.sqlite
php artisan migrate --force
php artisan db:seed
php artisan serve
```

Abre `http://127.0.0.1:8000`. El seeder agrega los cinco productos de ejemplo que falten y conserva los existentes. La configuración predeterminada usa SQLite, archivos para caché y sesiones, y cola síncrona.

## Despliegue en Railway

1. Sube este repositorio a GitHub y crea **un servicio** en Railway desde el repositorio. Usa Railpack como constructor y deja vacío **Custom Start Command** para que ejecute el archivo `start-container.sh` de la raíz. El servidor de Railpack escucha en todas las interfaces (`0.0.0.0`) y en `PORT`, el puerto que asigna Railway.
2. Agrega un **volumen persistente** al servicio con ruta de montaje `/app/data`. El archivo SQLite quedará en `/app/data/database.sqlite`. El script detiene el arranque si falta el volumen o si `DB_DATABASE` apunta fuera de él, para evitar crear una base efímera. No montes el volumen sobre `/app/database`, ya que ocultaría las migraciones del proyecto. Railway no monta volúmenes durante el build ni los comandos de predespliegue.
3. Configura estas variables en el servicio. Genera `APP_KEY` localmente con `php artisan key:generate --show`; conserva el mismo valor en todos los reinicios. En `APP_URL`, usa el dominio que generes en **Settings → Networking → Generate Domain**.

```env
APP_NAME="Inventario Web"
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:PEGA_AQUI_TU_CLAVE
APP_URL=https://TU_DOMINIO.up.railway.app
DB_CONNECTION=sqlite
DB_DATABASE=/app/data/database.sqlite
CACHE_STORE=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync
LOG_CHANNEL=stderr
```

4. Deja vacío **Pre-deploy Command**. El script de arranque limpia la configuración cacheada, prepara SQLite y ejecuta `php artisan migrate --force` con el volumen ya montado. Este comando aplica solo migraciones pendientes: no borra productos ni ejecuta seeders. Después inicia FrankenPHP con la configuración Caddy de Railpack, que utiliza `PORT`.
5. Si quieres los productos de ejemplo, ejecuta `php artisan db:seed --force` dentro del servicio una vez desplegado. El seeder se puede repetir sin crear filas duplicadas para los nombres de ejemplo. No uses `migrate:fresh` ni `migrate:refresh` en producción.

Antes de desplegar una aplicación que ya tenga productos en otro archivo SQLite, copia ese archivo al volumen y usa su ruta en `DB_DATABASE`. Un volumen nuevo comienza con una base vacía.

El archivo `.env` está excluido de Git por `.gitignore`. Configura secretos directamente en las variables de Railway y revisa con `git ls-files .env` que el archivo no esté versionado antes de publicar.

Para verificar localmente el CRUD, ejecuta `./vendor/bin/phpunit`; las pruebas usan SQLite en memoria.

Referencias: [Railpack para PHP/Laravel](https://railpack.com/languages/php/), [volúmenes en Railway](https://docs.railway.com/volumes), [comando de arranque](https://docs.railway.com/deployments/start-command).
