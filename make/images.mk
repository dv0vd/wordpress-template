podman-pull-images:
	podman pull docker.io/wordpress:7.1.5-php8.5-fpm
	podman pull docker.io/mariadb:13.0.2
	podman pull docker.io/nginx:1.31.9
	podman pull docker.io/certbot/certbot:v5.10.0
ifeq ($(EA_ENABLED),true)
	podman pull docker.io/alextselegidis/easyappointments:1.6.0
endif
ifeq ($(EMAIL_ENABLED),true)
	podman pull ghcr.io/docker-mailserver/docker-mailserver:15.1.0
endif

	podman save docker.io/wordpress:7.1.5-php8.5-fpm > ./deployment/images/wordpress.tar
	podman save docker.io/mariadb:13.0.2 > ./deployment/images/mariadb.tar
	podman save docker.io/nginx:1.31.9 > ./deployment/images/nginx.tar
	podman save docker.io/certbot/certbot:v5.10.0 > ./deployment/images/certbot.tar
ifeq ($(EA_ENABLED),true)
	podman save docker.io/alextselegidis/easyappointments:1.6.0 > ./deployment/images/easyappointments.tar
endif
ifeq ($(EMAIL_ENABLED),true)
	podman save ghcr.io/docker-mailserver/docker-mailserver:15.1.0 > ./deployment/images/docker-mailserver.tar
endif

podman-load-images:
	podman load < ./deployment/images/wordpress.tar
	podman load < ./deployment/images/mariadb.tar
	podman load < ./deployment/images/nginx.tar
	podman load < ./deployment/images/certbot.tar
ifeq ($(EA_ENABLED),true)
	podman load < ./deployment/images/easyappointments.tar
endif
ifeq ($(EMAIL_ENABLED),true)
	podman load < ./deployment/images/docker-mailserver.tar
endif
