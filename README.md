# Baikal Docker image

This image runs [Baikal](https://sabre.io/baikal/), a CalDAV and CardDAV server,
with Apache and PHP. It builds Baikal 0.13.0 on `php:8.4-apache`.

## Run

Build the image:

```sh
docker build -t baikal .
```

Run it with persistent Baikal data:

```sh
docker run -d \
  --name baikal \
  --publish 8080:80 \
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

## Ports and commands

Apache listens on container port `80`. The example publishes it on host port
`8080`. The default command is `apache2-foreground`.
