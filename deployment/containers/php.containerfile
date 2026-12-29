FROM docker.io/wordpress:7.1.5-php8.5-fpm

RUN docker-php-ext-install pdo_mysql

RUN pecl install redis \
    && docker-php-ext-enable redis
