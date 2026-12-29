start-wordpress:
	- chmod a+rwX ./src
	- podman run \
		-d \
		--name wordpress \
		-v ./src/:/var/www/html \
		-v ./deployment/configs/php/uploads.ini:/usr/local/etc/php/conf.d/uploads.ini:ro \
		-v ./deployment/configs/php/opcache.ini:/usr/local/etc/php/conf.d/opcache.ini:ro \
		-e WORDPRESS_DB_HOST=${DB_HOST} \
		-e WORDPRESS_DB_USER=${DB_USER} \
		-e WORDPRESS_DB_PASSWORD=${DB_PASSWORD} \
		-e WORDPRESS_DB_NAME=${DB_NAME} \
		-e WORDPRESS_TABLE_PREFIX="$(subst -,_,${APP_NAME})_" \
		-e WP_REDIS_HOST=redis \
		-e WP_REDIS_PREFIX="$(subst -,_,${APP_NAME})_" \
		--network podman_network \
		--dns 10.0.2.1 \
		--dns 1.1.1.1 \
		--dns 8.8.8.8 \
		--restart unless-stopped \
		--memory=${WORDPRESS_MEMORY} \
		--cpus=${WORDPRESS_CPUS} \
		--cgroup-parent=/podman-group.slice \
		dv0vd-wordpress:latest
	- podman network connect pihole_network wordpress

start-db:
	- mkdir -p ./deployment/data/mariadb/data
	- podman run \
	-d \
	--name db \
	-v ./deployment/data/mariadb/data:/var/lib/mysql \
	-e MARIADB_DATABASE=${DB_NAME} \
	-e MARIADB_USER=${DB_USER} \
	-e MARIADB_PASSWORD=${DB_PASSWORD} \
	-e MARIADB_ROOT_PASSWORD=${DB_ROOT_PASSWORD} \
	-p 127.0.0.1:${DB_HOST_PORT}:3306 \
	--network podman_network \
	--restart unless-stopped \
	--memory=${DB_MEMORY} \
	--cpus=${DB_CPUS} \
	--cgroup-parent=/podman-group.slice \
	docker.io/mariadb:13.0.2

start-nginx:
	- bash -c "set -a; . .env; set +a; envsubst '\$$BASE_URL' < ./deployment/configs/nginx/nginx_env.conf > ./deployment/configs/nginx/nginx.conf"
	- bash -c "set -a; . .env; set +a; if [ -n \"\$$OLD_BASE_URL\" ]; then envsubst '\$$BASE_URL \$$OLD_BASE_URL' < ./deployment/configs/nginx/old-site-redirect_env.conf > ./deployment/configs/nginx/old-site-redirect.conf; else printf '' > ./deployment/configs/nginx/old-site-redirect.conf; fi"
	- bash -c "set -a; . .env; set +a; if [ \"\$$EA_ENABLED\" = \"true\" ]; then envsubst '\$$EA_URL \$$BASE_URL' < ./deployment/configs/nginx/easyappointments_env.conf > ./deployment/configs/nginx/easyappointments.conf; else printf '' > ./deployment/configs/nginx/easyappointments.conf; fi"
	-@ rm ./deployment/data/nginx/logs/access.log
	-@ rm ./deployment/data/nginx/logs/error.log
	- podman run \
		-d \
		--name nginx \
		--network podman_network \
		--dns 10.0.2.1 \
		--dns 1.1.1.1 \
		--dns 8.8.8.8 \
		-v ./deployment/configs/nginx/nginx.conf:/etc/nginx/nginx.conf:ro \
		-v ./deployment/configs/nginx/old-site-redirect.conf:/etc/nginx/conf.d/old-site-redirect.conf:ro \
		-v ./deployment/configs/nginx/easyappointments.conf:/etc/nginx/conf.d/easyappointments.conf:ro \
		-v ./deployment/configs/nginx/.htpasswd:/etc/nginx/.htpasswd:ro \
		-v ./deployment/data/nginx/logs:/var/log/nginx \
		-v ./deployment/data/letsencrypt/acme:/app/letsencrypt/acme:ro \
		-v ./deployment/data/letsencrypt/data:/app/letsencrypt/certificates:ro \
		-v ./src/:/var/www/html \
		-p 80:80 \
		-p 443:443 \
		--restart unless-stopped \
		--memory=${NGINX_MEMORY} \
		--cpus=${NGINX_CPUS} \
		--cgroup-parent=/podman-group.slice \
		docker.io/nginx:1.31.9
	- podman network connect pihole_network nginx

start-nginx-certbot:
	- bash -c "set -a; . .env; set +a; envsubst '\$$BASE_URL' < ./deployment/configs/nginx/certbot_env.conf > ./deployment/configs/nginx/nginx.conf"
	-@ rm ./deployment/data/nginx/logs/access.log
	-@ rm ./deployment/data/nginx/logs/error.log
	- podman run \
	-d \
	--name nginx \
	--network podman_network \
	-v ./deployment/configs/nginx/nginx.conf:/etc/nginx/nginx.conf:ro \
	-v ./deployment/data/nginx/logs:/var/log/nginx \
	-v ./deployment/data/letsencrypt/acme:/app/letsencrypt/acme:ro \
	-v ./src/:/var/www/html \
	-p 80:80 \
	--restart unless-stopped \
	--memory=${NGINX_MEMORY} \
	--cpus=${NGINX_CPUS} \
	--cgroup-parent=/podman-group.slice \
	docker.io/nginx:1.31.9

start-nginx-local:
	- bash -c "set -a; . .env; set +a; envsubst '\$$BASE_URL' < ./deployment/configs/nginx/local_env.conf > ./deployment/configs/nginx/nginx.conf"
	- bash -c "set -a; . .env; set +a; if [ \"\$$EA_ENABLED\" = \"true\" ]; then envsubst '\$$EA_URL \$$BASE_URL' < ./deployment/configs/nginx/easyappointments_local_env.conf > ./deployment/configs/nginx/easyappointments.conf; else printf '' > ./deployment/configs/nginx/easyappointments.conf; fi"
	-@ rm ./deployment/data/nginx/logs/access.log
	-@ rm ./deployment/data/nginx/logs/error.log
	- podman run \
	-d \
	--name nginx \
	--network podman_network \
	-v ./deployment/configs/nginx/nginx.conf:/etc/nginx/nginx.conf:ro \
	-v ./deployment/configs/nginx/.htpasswd:/etc/nginx/.htpasswd:ro \
	-v ./deployment/configs/nginx/easyappointments.conf:/etc/nginx/conf.d/easyappointments.conf:ro \
	-v ./deployment/configs/nginx:/deployment/nginx:ro \
	-v ./deployment/data/nginx/logs:/var/log/nginx \
	-v ./src/:/var/www/html \
	-p ${NGINX_LOCAL_PORT}:443 \
	--restart unless-stopped \
	--memory=${NGINX_MEMORY} \
	--cpus=${NGINX_CPUS} \
	docker.io/nginx:1.31.9

start-fail2ban:
	systemctl start fail2ban

start-easyappointments:
	- chmod -R a+rwX ./deployment/data/easyappointments/data
	- podman run \
		-d \
		--name easyappointments \
		-v ./deployment/data/easyappointments/data:/var/www/html/storage \
		-v ./deployment/configs/easyappointments/remoteip.conf:/etc/apache2/conf-enabled/zz-easyappointments-remoteip.conf:ro \
		-v ./deployment/configs/easyappointments/security_headers.php:/var/www/html/application/hooks/security_headers.php:ro \
		-e BASE_URL=https://${EA_URL}.${BASE_URL} \
		-e DB_HOST=easyappointments-db \
		-e DB_NAME=${EA_DB_NAME} \
		-e DB_USERNAME=${EA_DB_USER} \
		-e DB_PASSWORD=${EA_DB_PASSWORD} \
		-e MAIL_PROTOCOL=smtp \
		-e MAIL_SMTP_DEBUG=0 \
		-e MAIL_SMTP_AUTH=1 \
		-e MAIL_SMTP_CRYPTO=${SMTP_CRYPTO} \
		-e MAIL_SMTP_HOST=${SMTP_HOST} \
		-e MAIL_SMTP_USER=${SMTP_USER} \
		-e MAIL_SMTP_PASS=${SMTP_PASS} \
		-e MAIL_SMTP_PORT=${SMTP_PORT} \
		-e MAIL_FROM_NAME=${SMTP_FROM_NAME} \
		-e MAIL_FROM_ADDRESS=${SMTP_FROM_ADDRESS} \
		-e MAIL_REPLY_TO_ADDRESS=${SMTP_FROM_ADDRESS} \
		-p 127.0.0.1:${EA_HOST_PORT}:80 \
		--network podman_network \
		--dns 10.0.2.1 \
		--dns 1.1.1.1 \
		--dns 8.8.8.8 \
		--restart unless-stopped \
		--memory=${EA_MEMORY} \
		--cpus=${EA_CPUS} \
		--cgroup-parent=/podman-group.slice \
		docker.io/alextselegidis/easyappointments:1.6.0
	- podman network connect pihole_network easyappointments

start-easyappointments-db:
	- podman run \
	-d \
	--name easyappointments-db \
	-v ./deployment/data/easyappointments/mariadb/data:/var/lib/mysql \
	-v ./deployment/data/easyappointments/mariadb/backups:/backups \
	-e MARIADB_DATABASE=${EA_DB_NAME} \
	-e MARIADB_USER=${EA_DB_USER} \
	-e MARIADB_PASSWORD=${EA_DB_PASSWORD} \
	-e MARIADB_ROOT_PASSWORD=${EA_DB_ROOT_PASSWORD} \
	-p 127.0.0.1:${EA_DB_HOST_PORT}:3306 \
	--network podman_network \
	--restart unless-stopped \
	--memory=${EA_DB_MEMORY} \
	--cpus=${EA_DB_CPUS} \
	--cgroup-parent=/podman-group.slice \
	docker.io/mariadb:13.0.2

start-email:
	- bash -c "set -a; . .env; set +a; envsubst < ./deployment/configs/email/dovecot_env.cf > ./deployment/data/email/configs/dovecot.cf"
	- bash -c "set -a; . .env; set +a; envsubst < ./deployment/configs/email/postfix-virtual_env.cf > ./deployment/data/email/configs/postfix-virtual.cf"
	- podman run \
		-d \
		--name email \
		--network podman_network \
		--dns 10.0.2.1 \
		--dns 1.1.1.1 \
		--dns 8.8.8.8 \
		-e OVERRIDE_HOSTNAME=mail.${BASE_URL} \
		-e TZ=UTC \
		-e ENABLE_AMAVIS=0 \
		-e ENABLE_POP3=1 \
		-e ENABLE_IMAP=1 \
		-e ENABLE_CLAMAV=0 \
		-e ENABLE_FAIL2BAN=0 \
		-e SSL_TYPE=letsencrypt \
		-e SSL_DOMAIN=mail.${BASE_URL} \
		-e SPOOF_PROTECTION=1 \
		-e POSTMASTER_ADDRESS=postmaster@${BASE_URL} \
		-e ENABLE_UPDATE_CHECK=0 \
		-e ENABLE_RSPAMD=0 \
		-e ENABLE_SPAMASSASSIN=0 \
		-e ENABLE_DNSBL=0 \
		-e ENABLE_MTA_STS=1 \
		-e ENABLE_OPENDKIM=1 \
		-e ENABLE_OPENDMARC=1 \
		-e ENABLE_POLICYD_SPF=1 \
		-e ENABLE_SRS=0 \
		-e POSTFIX_REJECT_UNKNOWN_CLIENT_HOSTNAME=0 \
		-e ENABLE_QUOTAS=1 \
		-e POSTFIX_MESSAGE_SIZE_LIMIT=52428800 \
		-v ./deployment/data/email/data:/var/mail \
		-v ./deployment/data/email/state:/var/mail-state \
		-v ./deployment/data/email/logs:/var/log/mail \
		-v ./deployment/data/email/configs:/tmp/docker-mailserver \
		-v ./deployment/data/letsencrypt/data:/etc/letsencrypt:ro \
		-p 25:25 \
		-p 465:465 \
		-p 993:993 \
		--restart unless-stopped \
		--memory=${EMAIL_MEMORY} \
		--cpus=${EMAIL_CPUS} \
		--cgroup-parent=/podman-group.slice \
		ghcr.io/docker-mailserver/docker-mailserver:15.1.0
	- podman network connect pihole_network email

start-redis:
	- podman run \
		-d \
		--name redis \
		--network podman_network \
		--restart unless-stopped \
		--memory=${REDIS_MEMORY} \
		--cpus=${REDIS_CPUS} \
		--cgroup-parent=/podman-group.slice \
		docker.io/redis:8.6.10-alpine

start-memcached:
	- podman run \
		-d \
		--name memcached \
		--network podman_network \
		--restart unless-stopped \
		--memory=${MEMCACHED_MEMORY} \
		--cpus=${MEMCACHED_CPUS} \
		--cgroup-parent=/podman-group.slice \
		docker.io/memcached:1.6.47

start-pihole:
	- rm deployment/data/pihole/data/pihole-FTL.db*
	- sysctl -w net.ipv4.ip_nonlocal_bind=1
	- podman run \
		-d \
		--name pihole \
		--network pihole_network \
		--dns 10.0.2.1 \
		--dns 1.1.1.1 \
		--dns 8.8.8.8 \
		-p 10.0.2.1:53:53/tcp \
		-p 10.0.2.1:53:53/udp \
		-p 127.0.0.1:53:53/tcp \
		-p 127.0.0.1:53:53/udp \
		-p 127.0.0.1:8080:80 \
		-e TZ=UTC \
		-e FTLCONF_webserver_api_password=${PIHOLE_ADMIN_PASSWORD} \
		-v ./deployment/data/pihole/data:/etc/pihole \
		--restart unless-stopped \
		--memory=${PIHOLE_MEMORY} \
		--cpus=${PIHOLE_CPUS} \
		--shm-size=${PIHOLE_SHM_SIZE} \
		--cgroup-parent=/podman-group.slice \
		docker.io/pihole/pihole:2026.12.0
