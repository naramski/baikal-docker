FROM php:8.4-apache

# Baikal release (https://github.com/sabre-io/Baikal/releases).
# The CI also publishes the image with this version as tag (.github/workflows/docker-image.yml).
ARG BAIKAL_VERSION=0.13.1

RUN apt update && apt upgrade -y

RUN apt install -y wget unzip
RUN docker-php-ext-install pdo pdo_mysql mysqli

RUN wget -O /tmp/baikal.zip https://github.com/sabre-io/Baikal/releases/download/${BAIKAL_VERSION}/baikal-${BAIKAL_VERSION}.zip
RUN unzip /tmp/baikal.zip -d /var/www/

RUN rm -rf /var/www/html && ln -sT /var/www/baikal/html /var/www/html

RUN chown -R www-data:www-data /var/www/baikal

RUN apt-get purge --yes --force-yes --auto-remove wget unzip
RUN apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Rootless: Apache runs as www-data (uid 33) and listens on port 8080, because a
# non-root user cannot bind a port below 1024. The run, lock and log directories
# of the base image are already writable by www-data.
RUN sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf

# Virtual host on 8080, with the https redirect of /.well-known/caldav|carddav
# behind a reverse proxy (needs mod_rewrite, see apache/000-default.conf).
COPY apache/000-default.conf /etc/apache2/sites-available/000-default.conf
RUN a2enmod rewrite

USER www-data
EXPOSE 8080

CMD ["apache2-foreground"]
