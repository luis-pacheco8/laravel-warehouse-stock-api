FROM php:8.3-cli

RUN apt-get update && apt-get install -y \
    git unzip libsqlite3-dev libzip-dev \
    && docker-php-ext-install pdo pdo_sqlite zip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
COPY . .

RUN mkdir -p storage/framework/sessions storage/framework/views storage/framework/cache/data storage/logs bootstrap/cache database \
    && chmod -R 775 storage bootstrap/cache database

RUN composer install --no-dev --optimize-autoloader --no-interaction

RUN cp -n .env.example .env || true \
    && sed -i 's/^APP_ENV=.*/APP_ENV=production/' .env \
    && sed -i 's/^APP_DEBUG=.*/APP_DEBUG=false/' .env \
    && sed -i 's/^DB_CONNECTION=.*/DB_CONNECTION=sqlite/' .env \
    && sed -i '/^DB_DATABASE=/d' .env \
    && echo "DB_DATABASE=/var/www/html/database/database.sqlite" >> .env \
    && sed -i 's/^SESSION_DRIVER=.*/SESSION_DRIVER=array/' .env \
    && sed -i 's/^CACHE_STORE=.*/CACHE_STORE=array/' .env \
    && touch database/database.sqlite \
    && chmod -R 775 storage bootstrap/cache database \
    && php artisan key:generate --force \
    && php artisan migrate:fresh --seed --force

EXPOSE 10000

CMD ["sh", "-c", "php artisan serve --host=0.0.0.0 --port=${PORT:-10000}"]
