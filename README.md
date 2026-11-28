# CPalius CMF — Docker

The official Docker image for [CPalius CMF](https://github.com/CPalius/CPalius-Core).
It is a modular content management framework built on PHP 8.4 and Symfony.

```
ghcr.io/cpalius/cpalius:2.2.72
```

The image contains PHP 8.4, Apache and the official release package.
The package is downloaded from the CPalius update server and checked against its SHA-256 before it goes into the image.
Images are built for `linux/amd64` and `linux/arm64`.

## Quick start (Docker Compose)

```yaml
services:
  cpalius:
    image: ghcr.io/cpalius/cpalius:2.2.72
    ports:
      - "8080:80"
    volumes:
      - cpalius_html:/var/www/html
    depends_on:
      - db
    restart: unless-stopped

  db:
    image: mysql:8.4
    environment:
      MYSQL_DATABASE: cpalius
      MYSQL_USER: cpalius
      MYSQL_PASSWORD: change-this-password
      MYSQL_RANDOM_ROOT_PASSWORD: "1"
    volumes:
      - cpalius_db:/var/lib/mysql
    restart: unless-stopped

volumes:
  cpalius_html:
  cpalius_db:
```

```bash
docker compose up -d
```

Open `http://localhost:8080`. The installer starts on its own. On the database step, enter:

| Field | Value |
|---|---|
| Host | `db` |
| Port | `3306` |
| Database | `cpalius` |
| User | `cpalius` |
| Password | the `MYSQL_PASSWORD` you set |

The installer then creates the first administrator account.

## Panelica

You can install CPalius with one click from the Panelica Docker Manager → App Store.
The template is in [`panelica/cpalius.json`](panelica/cpalius.json). Panelica generates the database password and shows it on the credentials card after deploy.
On Panelica the database host is `cpalius-db`.

## How the image works

| Item | Details |
|---|---|
| Web root | `/var/www/html/public` (Apache, `mod_rewrite` enabled) |
| Data | All of `/var/www/html`: `.env`, modules, themes, uploads, cache. Keep it on a volume. |
| First start | If the volume is empty, the release files are copied into it. |
| Updates | Install them from the admin panel (**Updates**). Your files stay on the volume. A new image tag matters only for new installs. |
| Scheduled tasks | `cp:cron:run` runs inside the container once a minute after installation. To turn it off, set `CPALIUS_CRON=0` and use an external cron instead. |
| PHP | `memory_limit 512M`, `upload_max_filesize 64M`, OPcache enabled |
| Extensions | pdo_mysql, intl, zip, gd (jpeg/webp/freetype), opcache, plus the PHP standard set |
| Database | MySQL 8.0+ or MariaDB 10.6+ |

## Backup

Back up both volumes: `cpalius_html` (files) and `cpalius_db` (database).

```bash
docker compose exec db sh -c 'mysqldump -u cpalius -p"$MYSQL_PASSWORD" cpalius' > cpalius.sql
docker run --rm -v cpalius_html:/data -v "$PWD":/backup alpine tar czf /backup/cpalius-files.tgz -C /data .
```

## Building it yourself

```bash
docker build -t cpalius:local .
```

To ship a new version, change `CPALIUS_VERSION` and `CPALIUS_SHA256` in the `Dockerfile`. The values are in [latest.json](https://com.net.tr/CPalius/latest.json).
A push to `main` builds the image with GitHub Actions and publishes it to `ghcr.io/cpalius/cpalius` with the tags `X.Y.Z`, `X.Y` and `latest`.

## License

CPalius CMF is distributed under its own license. See [CPalius-Core](https://github.com/CPalius/CPalius-Core).
