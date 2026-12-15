# Baikal Docker image

This image runs [Baikal](https://sabre.io/baikal/), a CalDAV and CardDAV server,
with Apache and PHP. It builds Baikal 0.13.1 on `php:8.4-apache`.

## Run

Build the image:

```sh
docker build -t baikal .
```

Run it with persistent Baikal data:

```sh
docker run -d \
  --name baikal \
  --publish 8080:8080 \
  --volume baikal-config:/var/www/baikal/config \
  --volume baikal-data:/var/www/baikal/Specific \
  baikal
```

On first startup, open `http://localhost:8080/admin/` and follow Baikal's
setup wizard to set the administrator password and configure the database.
For MySQL or MariaDB, use a database server reachable from the container and
enter its connection details in the wizard.

## Configuration and data

Baikal manages `/var/www/baikal/config/baikal.yaml` through its administration
interface. The Docker image no longer generates this file from `BAIKAL_*`
environment variables.

The `baikal-config` volume persists the configuration. The `baikal-data`
volume persists instance data, including the database when using SQLite. If
you're upgrading an installation that already mounts a volume at
`/var/www/baikal`, keep using that mount to retain its existing configuration
and data. Use the two mounts shown above for new installations.

## Ports, user and commands

The image runs rootless: Apache runs as `www-data` (uid 33, gid 33) and listens
on container port `8080`. The default command is `apache2-foreground`.

The mounted volumes must be writable by uid 33. Docker named volumes get the
owner of the image directory, but a bind mount or a network share (NFS) must be
changed by hand, for example `chown -R 33:33 <dir>` (in Kubernetes, an
initContainer running as root).

Earlier images (only published as `latest`) ran Apache as root on port `80`:
when you upgrade from one of them, change the published port (`8080:80` becomes `8080:8080`) and the
owner of the volumes.

## Behind a reverse proxy

`/.well-known/caldav` and `/.well-known/carddav` (CalDAV / CardDAV discovery)
redirect to `/dav.php`. Behind a TLS reverse proxy, Apache receives plain HTTP
and the redirect of Baikal's `.htaccess` would point to `http://`. When the
proxy sends `X-Forwarded-Proto: https`, the virtual host of the image
(`apache/000-default.conf`, `mod_rewrite`) redirects to
`https://<Host>/dav.php` instead. The proxy must set this header itself
(Traefik, nginx `proxy_set_header X-Forwarded-Proto $scheme`) and pass the
public `Host` header.

## Versions

The Baikal version is set by `ARG BAIKAL_VERSION` in the `Dockerfile`. Each push
on `master` publishes `naramski/baikal:latest` and `naramski/baikal:<version>`
(for example `0.13.1`) on Docker Hub. A git tag `vX.Y.Z` publishes `X.Y.Z`.

Pin a version (and its digest) in deployments rather than `latest`.
