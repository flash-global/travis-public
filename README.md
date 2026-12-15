# Travis

## Mindset

The goal of this project is to standardize the usage of 
Travis CI on the Redspher group.

We use the [Travis importation feature](https://docs.travis-ci.com/user/build-config-imports/) to have most flexibility possible.

With this project you can test and deploy easily and you cans extend this standards for specific projects.

## Architecture of the project

On the root directory you can fin all common include not specific for a language.

You can find one directory by language.

Each directory have a common.yml with by default an import to default_tests.yml.

We made that to force tests setup for each languages.


The deployment script made by infra use the CMDB. If you want deploy your application you must configure it. 

## Example of standard PHP library

```
language: php

php:
  - 7.0
  - 7.1
  - 7.2

import:
  - source: flash-global/travis:common.yml@master
    mode: deep_merge_append
  - source: flash-global/travis:php/common.yml@master
    mode: deep_merge_append
```

## Common import file

Check directly the file for more information of the usage.

## PHP: quality steps and PHP 8.6

`php/common.yml` installs the dependencies and imports `php/default_tests.yml`
(Codeception if `codeception.yml` exists, phpcs if `phpcs.xml` exists, `php -l`).

- `php/quality.yml` is an optional import. It runs PHPUnit, PHPStan and
  PHPCompatibility, each one only if the project has its config file
  (`phpunit.xml(.dist)`, `phpstan.neon(.dist)`, `phpcompat.xml(.dist)`).
- PHP versions are declared by the project. Travis has no PHP 8.6 archive yet,
  so `8.6` cannot be listed under `php:`. The project declares that job with a
  starting version Travis knows and `php_install_version=8.6`; `php/setup.yml`
  (imported by `php/common.yml`) installs PHP 8.6 from `ppa:ondrej/php` before
  the dependencies are installed.

```
language: php

php:
  - 8.3
  - 8.5

jobs:
  include:
    - name: PHP 8.6
      php: 8.5
      dist: noble
      env: php_install_version=8.6

import:
  - source: flash-global/travis-public:common.yml@master
    mode: deep_merge_append
  - source: flash-global/travis-public:php/common.yml@master
    mode: deep_merge_append
  - source: flash-global/travis-public:php/quality.yml@master
    mode: deep_merge_append
```

List at least two versions under `php:`: with a single one, Travis replaces
its job by the included one instead of adding it. The day Travis ships PHP 8.6,
drop the included job and add `8.6` to `php:`.
