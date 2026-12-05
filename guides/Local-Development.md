# Local development with PostgreSQL 19

## Install prerequisites

- **macOS** — Install and start [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/). macOS includes Bash. Install GnuPG with [Homebrew](https://brew.sh/) using `brew install gnupg`.
- **Linux** — Install [Docker Engine](https://docs.docker.com/engine/install/) and the [Docker Compose plugin](https://docs.docker.com/compose/install/linux/). On Ubuntu or Debian, install Bash and GnuPG with `sudo apt update && sudo apt install bash gnupg`.
- **Windows** — [Set up WSL 2 with Ubuntu](https://learn.microsoft.com/windows/wsl/install), then install and start [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/). Enable [Docker integration for your Ubuntu distribution](https://docs.docker.com/desktop/features/wsl/). In Ubuntu, run `sudo apt update && sudo apt install bash gnupg` and run the project commands from that same shell.

Check that Docker is running and that you have Compose v2.40 or later and GnuPG 2.2 or later:

```sh
docker info --format '{{.ServerVersion}}'
docker compose version
bash --version
gpg --version
```

## Start PgHero

From the repository root, run:

```sh
./docker/up.sh
```

On the first run, choose a **database password** and a separate **encryption passphrase**. PostgreSQL uses the password to authenticate connections. The passphrase encrypts the saved password in `.pghero-postgres-password.gpg`, which keeps a reusable plaintext credential out of the checkout and `.env`. On later runs, enter the passphrase to unlock the password so Compose can pass it to the containers as a secret. The containers receive the decrypted password for use at runtime.

Open [PgHero](http://127.0.0.1:3000/). The dashboard listens on loopback and opens without a browser login. Use this stack for local development.

For a local PostgreSQL client, connect to `127.0.0.1:55432` with database and username `pghero` and the database password you chose.

If a port is already in use, create a `.env` file in the repository root and set the port you want to change. For example, these settings move the dashboard to port 3001 and PostgreSQL to port 55433:

```dotenv
PGHERO_PORT=3001
PGHERO_POSTGRES_PORT=55433
```

Run the tests with the command below. The test container uses Ruby 4.0, PostgreSQL 19, and the Active Record 8.2 bundle from `gemfiles/activerecord82.gemfile`, matching the PostgreSQL 19 CI job. The suite resets the separate `pghero_test` database.

```sh
./docker/up.sh test
```

Run `docker compose down` to stop the stack and keep your data. **`docker compose down --volumes` deletes the PostgreSQL volume**, including both databases. The encrypted password file stays in the checkout.

## Fix a password mismatch

If PostgreSQL reports `password authentication failed`, run these commands on separate lines. The first updates PostgreSQL to use the saved password without deleting data. The second starts a fresh test container.

```sh
./docker/up.sh sync-password
./docker/up.sh test
```

Enter your encryption passphrase when prompted. If you already have a dashboard container, recreate it to load the updated password:

```sh
./docker/up.sh --no-deps --force-recreate pghero
```

If you're upgrading from the plaintext setup, choose a new database password when `sync-password` first prompts you. Once PgHero connects, delete the old `.pghero-postgres-password` file and remove any `PGHERO_POSTGRES_PASSWORD` entry from `.env`.
