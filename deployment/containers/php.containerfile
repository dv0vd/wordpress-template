FROM docker.io/wordpress:7.1.5-php8.5-fpm

RUN docker-php-ext-install pdo_mysql

RUN pecl install redis-6.4.0 \
    && docker-php-ext-enable redis

RUN apt-get update \
    && apt-get install -y --no-install-recommends libmemcached-dev zlib1g-dev \
    && pecl install memcached \
    && docker-php-ext-enable memcached \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
