# pg-ts-proxy

`pg-ts-proxy` temporarily exposes a Postgres (or other TCP) Docker container on
your host's Tailscale IP, using a throwaway `socat` container.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/fordnox/pg-ts-proxy/main/install.sh | sh
```

This installs `pg-ts-proxy` to `/usr/local/bin`, using `sudo` only if needed.
Run it again to update.

To install somewhere else:

```sh
curl -fsSL https://raw.githubusercontent.com/fordnox/pg-ts-proxy/main/install.sh | PG_TS_PROXY_INSTALL_DIR="$HOME/.local/bin" sh
```

Requires bash 4+, Docker and Tailscale.

## Usage

```sh
pg-ts-proxy list                 # show running containers
pg-ts-proxy start my-postgres    # expose one, prints a psql command
pg-ts-proxy status               # show active proxies
pg-ts-proxy stop                 # stop all proxies
```

Run `pg-ts-proxy help` for all options.

## Uninstall

```sh
pg-ts-proxy stop
sudo rm /usr/local/bin/pg-ts-proxy
```
