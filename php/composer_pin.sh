#!/bin/bash
# Temporary workaround, run by php/composer.yml.
#
# Composer 2.11+ sets CURLOPT_CERTINFO on every request, and a PHP whose curl
# is built on GnuTLS (the phpenv PHP of the Travis focal and jammy images)
# then fails every download with "curl error 27 ... Out of memory".
# Travis self-updates Composer in each job, so when both conditions are met
# Composer is replaced by the version below, after its checksum is verified.
# Every other setup is left alone: Composer 2.2 LTS on PHP 7.0/7.1, and PHP
# builds whose curl uses OpenSSL.
#
# Remove this file and php/composer.yml once a Composer release no longer
# breaks on GnuTLS.

composer_version="2.10.3"
composer_sha256="7a2d379d5b8ffdaa028580ef26494c36d2feef4b178d3dd1473a4dbc5e17c8d6"

if ! composer --version 2>/dev/null | grep -qE 'Composer version 2\.(1[1-9]|[2-9][0-9])\.' ||
   ! php -r '$v = curl_version(); exit(stripos($v["ssl_version"], "gnutls") === false ? 1 : 0);' 2>/dev/null; then
  echo "composer_pin.sh - nothing to do for $(composer --version 2>/dev/null | head -n 1)"
  exit 0
fi

echo "Composer 2.11+ with a GnuTLS curl cannot download anything, replacing it by Composer $composer_version"

composer_target="$(phpenv which composer 2>/dev/null || command -v composer)"
composer_phar="/tmp/composer-$composer_version.phar"

curl -fsSL -o "$composer_phar" "https://getcomposer.org/download/$composer_version/composer.phar" || exit 1
echo "$composer_sha256  $composer_phar" | sha256sum -c - || exit 1
install -m 0755 "$composer_phar" "$composer_target" 2>/dev/null ||
  sudo install -m 0755 "$composer_phar" "$composer_target" || exit 1

composer --version
