
# --------------------------------------------------
# Base image
# --------------------------------------------------

FROM mediawiki:latest

# Composer aus dem offiziellen Composer-Image übernehmen
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

ENV COMPOSER_ALLOW_SUPERUSER=1

# --------------------------------------------------
# System dependencies
# --------------------------------------------------

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    pandoc \
    poppler-utils \
    && rm -rf /var/lib/apt/lists/*

# --------------------------------------------------
# NativeMarkdown + Composer dependencies
# --------------------------------------------------

WORKDIR /var/www/html

RUN COMPOSER=composer.local.json composer require \
        --no-interaction \
        --no-update \
        professional-wiki/native-markdown:~1.0 \
    && composer update \
        --no-dev \
        --prefer-dist \
        --optimize-autoloader \
        --no-interaction

# --------------------------------------------------
# PandocUltimateConverter
# --------------------------------------------------

ARG PANDOC_CONVERTER_REF=main

RUN git clone \
    --depth 1 \
    --branch ${PANDOC_CONVERTER_REF} \
    https://github.com/Griboedow/PandocUltimateConverter.git \
    extensions/PandocUltimateConverter \
    && rm -rf extensions/PandocUltimateConverter/.git

# --------------------------------------------------
# Final checks
# --------------------------------------------------

RUN pandoc --version \
    && pdftotext -v \
    && tesseract --version \
    && php -r "require 'vendor/autoload.php'; \
       if (!class_exists('League\\\\CommonMark\\\\Environment\\\\Environment')) { \
           exit(1); \
       }"
