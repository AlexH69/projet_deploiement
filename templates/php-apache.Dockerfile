ARG VERSION=8.3
FROM php:${VERSION}-apache
COPY . /var/www/html
EXPOSE 80