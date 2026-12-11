# WordPress Template
## https://github.com/dv0vd/wordpress-template
Template for deploying a WordPress website with MariaDB, Nginx, Fail2ban, SSH hardening, Let's Encrypt certificates, and Podman-based container management.

## Getting started
1) Update packages index: `apt update`.
2) Install git: `apt install git -y`.
3) Copy storage-vps SSH private key to `/root/.ssh/backup-server` for storage vps backups. (optional, only when `BACKUP_ENABLED=true`)
4) Clone repo: `git clone -c core.filemode=false https://github.com/dv0vd/wordpress-template.git wordpress`.
5) Go to the project directory: `cd ./wordpress`.
6) Configure the `.env` file.
7) Run the initialization script `chmod +x ./deployment/scripts/init.sh && ./deployment/scripts/init.sh`.

## Old website redirect (optional)
Redirects requests of a previously used domain to the current one. `OLD_BASE_URL` — old host without scheme, e.g. `old-example.com`. The redirect works only if the variable is specified.

## Easy!Appointments (optional)
Online booking module, disabled by default. Set `EA_ENABLED=true` in `.env` to create and start it.

## Easy!Appointments database backup (optional)
Requires `BACKUP_ENABLED=true` and a running `easyappointments-db` container. Dumps are created with `mariadb-dump` and stored in `./deployment/data/easyappointments/mariadb/backups`. The last three dumps are kept: `0.dump` (newest), `1.dump` and `2.dump`.
1) `make easyappointments-backup-db` — create a `mariadb-dump` snapshot of the `EA_DB_NAME` database.
2) `make easyappointments-restore-db` — load the newest dump `0.dump` into the `EA_DB_NAME` database.
3) `make easyappointments-backup-to-storage-vps` — sync local dumps to the storage VPS (`wordpress-backup-<app-name>` rclone remote).
4) `make easyappointments-restore-from-storage-vps` — download dumps from the storage VPS to `./deployment/restore/easyappointments` (nothing is loaded into the database).

## Email server (optional)
Self-hosted email server based on docker-mailserver (Postfix + Dovecot), disabled by default. Set `EMAIL_ENABLED=true` in `.env` to create and start it. During initialization DKIM keys are generated and the `postmaster` mailbox is created.
1) `make email-init` — generate DKIM keys for the `<BASE_URL>` domain.
2) `make email-create-user username=<name>` — create the `<name>@<BASE_URL>` mailbox.
3) `make email-delete-user username=<name>` — delete the `<name>@<BASE_URL>` mailbox.
4) `make email-list-users` — list all mailboxes.
5) `make email-change-password username=<name>` — change the mailbox password.
6) `make email-get-user-quota username=<name>` — show the mailbox quota usage.
7) `make email-backup-to-storage-vps` — sync `./deployment/data/email` to the storage VPS (requires `BACKUP_ENABLED=true`, `wordpress-backup-<app-name>` rclone remote, path `RCLONE_PATH_EMAIL`).
8) `make email-restore-from-storage-vps` — download email data from the storage VPS to `./deployment/restore/email` (nothing is loaded into the server).

