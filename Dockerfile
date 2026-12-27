# syntax=docker/dockerfile:1
# Container of a PHP or WordPress website: Apache with mod_php (so .htaccess works as on ordinary hosting) and WP-CLI.
# Wings runs it as a user without a name, with a read-only system, /home/container as the only disk and /tmp in memory.
# The program that runs in it (website/run.php) comes from the API, so a change there needs no new image.
ARG PHP=8.4
FROM php:${PHP}-apache-trixie

ADD --chmod=755 --checksum=sha256:2f9a863fcf606b8180893334724f6bd5cb1581fbbe168d433432334d250b3161 \
    https://github.com/mlocati/docker-php-extension-installer/releases/download/2.13.4/install-php-extensions /usr/local/bin/
ADD --chmod=755 --checksum=sha256:9fa301a5a49818abc77f5a0c70656978487cefc53150c1abc3ac2562d733a161 \
    https://github.com/wp-cli/wp-cli/releases/download/v3.0.1/wp-cli-3.0.1.phar /usr/local/bin/wp

RUN set -eu; \
    install-php-extensions apcu bcmath exif gd gettext imagick intl mysqli opcache pcntl pdo_mysql soap zip; \
    apt-get update; \
    apt-get -y upgrade; \
    apt-get install -y --no-install-recommends less mariadb-client tini unzip; \
    rm -rf /var/lib/apt/lists/* /var/log/* /etc/apache2/sites-enabled /etc/apache2/conf-enabled /var/www/html; \
    a2enmod -q deflate expires filter headers mime remoteip rewrite setenvif; \
    a2dismod -qf autoindex status

COPY apache.conf /etc/apache2/ney.conf
COPY php.ini /usr/local/etc/php/conf.d/zz-ney.ini
COPY start.html /usr/share/ney/start.html
COPY --chmod=755 entrypoint.sh /entrypoint.sh

ENV HOME=/home/container
WORKDIR /home/container
STOPSIGNAL SIGTERM
ENTRYPOINT ["/usr/bin/tini", "--", "/entrypoint.sh"]
CMD []
