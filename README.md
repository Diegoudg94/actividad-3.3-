# Inventario Web

Aplicación universitaria básica para consultar, agregar, editar y eliminar productos ficticios. Está hecha con Laravel 13, PHP 8.3 o superior, Blade, Eloquent, MySQL, HTML5 y Bootstrap 5 por CDN. No requiere Node.js, NPM ni Vite.

## Ejecución local en macOS

Requisitos: PHP 8.3 o superior con `pdo_mysql`, Composer 2 y MySQL. Se pueden instalar con Homebrew (`brew install php composer mysql`). Inicia MySQL con `brew services start mysql` y crea la base de datos:

```bash
mysql -u root -p -e 'CREATE DATABASE inventario_web CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;'
```

Desde la carpeta del proyecto, ejecuta:

```bash
composer install
cp .env.example .env
php artisan key:generate
```

Edita `.env` con el usuario y contraseña de tu MySQL local. Conserva `DB_CONNECTION=mysql`, `SESSION_DRIVER=file`, `CACHE_STORE=file` y `QUEUE_CONNECTION=sync`. Nunca publiques `.env` ni la clave de la aplicación.

```bash
php artisan migrate
php artisan db:seed --class=ProductoSeeder
php artisan serve
```

Abre `http://127.0.0.1:8000`. El seeder inserta cinco productos ficticios; ejecútalo **una sola vez** en cada base de datos para evitar duplicados. Para comprobar las operaciones CRUD sin modificar MySQL, ejecuta `./vendor/bin/phpunit tests/Feature/ProductoCrudTest.php`; las pruebas usan SQLite en memoria.

## Subir a GitHub

Crea un repositorio vacío en GitHub. Luego, en esta carpeta:

```bash
git init
git add .
git commit -m "Crear Inventario Web"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/inventario-web.git
git push -u origin main
```

Sustituye `TU_USUARIO` por tu cuenta. El archivo `.gitignore` excluye `.env`, `vendor` y archivos temporales; `composer.lock` sí debe quedar en Git.

## Despliegue en Railway

1. En Railway, crea un proyecto con **Deploy from GitHub repo** y selecciona el repositorio. Railway detecta Laravel y lo ejecuta mediante su construcción nativa; no se necesita Dockerfile ni comando de NPM.
2. En el mismo proyecto, agrega una base de datos MySQL con **+ New → Database → MySQL**. Deben quedar exactamente dos servicios: la aplicación y MySQL.
3. En el servicio de la aplicación, agrega estas variables. Genera el valor de `APP_KEY` con `php artisan key:generate --show` en tu equipo y pega la salida completa. En `APP_URL`, coloca el dominio público completo una vez generado.

```env
APP_NAME="Inventario Web"
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:PEGA_AQUI_TU_CLAVE
APP_URL=https://TU_DOMINIO.up.railway.app

DB_CONNECTION=mysql
DB_HOST=${{MySQL.MYSQLHOST}}
DB_PORT=${{MySQL.MYSQLPORT}}
DB_DATABASE=${{MySQL.MYSQLDATABASE}}
DB_USERNAME=${{MySQL.MYSQLUSER}}
DB_PASSWORD=${{MySQL.MYSQLPASSWORD}}

SESSION_DRIVER=file
CACHE_STORE=file
QUEUE_CONNECTION=sync
LOG_CHANNEL=stderr
```

El prefijo `MySQL` en las referencias debe coincidir **exactamente** con el nombre que Railway muestra para el servicio de la base de datos. Si el servicio tiene otro nombre, reemplaza `MySQL` por ese nombre en las cinco referencias. Mantén `APP_DEBUG=false` en producción.

4. En **Settings → Deploy → Pre-deploy Command** del servicio Laravel, configura `php artisan migrate --force`. Este comando aplica solo las migraciones pendientes; no borra datos existentes.
5. Despliega la aplicación. En **Settings → Networking**, pulsa **Generate Domain**. Copia la URL `https://...` a `APP_URL` y vuelve a desplegar si Railway lo solicita.
6. Si quieres los cinco productos de ejemplo en Railway, instala e inicia sesión en Railway CLI, vincula el proyecto con `railway link` y ejecuta **una sola vez**:

```bash
railway ssh --service NOMBRE_DEL_SERVICIO_LARAVEL -- php artisan db:seed --class=ProductoSeeder --force
```

Sustituye `NOMBRE_DEL_SERVICIO_LARAVEL` por el nombre real del servicio de la aplicación. El comando se ejecuta dentro del servicio desplegado y puede alcanzar la base de datos privada. **No** agregues el seeder al comando de predespliegue, pues repetiría los productos. No uses `migrate:fresh` en producción.

Fuentes oficiales: [guía de Laravel en Railway](https://railway.com/guides/laravel), [MySQL en Railway](https://docs.railway.com/databases/mysql), [comando de predespliegue](https://docs.railway.com/deployments/pre-deploy-command) y [Railway SSH](https://docs.railway.com/cli/ssh).

# actividad-3.3-
