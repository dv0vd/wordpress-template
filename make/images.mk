podman-build-images:
	podman build \
		--network=host \
		-t dv0vd-wordpress:latest \
		-f ./deployment/containers/php.containerfile \
		.
	podman save dv0vd-wordpress:latest > ./deployment/images/wordpress.tar

podman-pull-images:
	podman pull docker.io/mariadb:13.0.2
	podman pull docker.io/nginx:1.31.9
	podman pull docker.io/certbot/certbot:v5.10.0
	podman pull docker.io/redis:8.6.10-alpine
	podman pull docker.io/memcached:1.6.47
	podman pull docker.io/pihole/pihole:2026.12.0
ifeq ($(EA_ENABLED),true)
	podman pull docker.io/alextselegidis/easyappointments:1.6.0
endif
ifeq ($(EMAIL_ENABLED),true)
	podman pull ghcr.io/docker-mailserver/docker-mailserver:15.1.0
endif
	
	$(MAKE) podman-build-images
	
	podman save docker.io/mariadb:13.0.2 > ./deployment/images/mariadb.tar
	podman save docker.io/nginx:1.31.9 > ./deployment/images/nginx.tar
	podman save docker.io/certbot/certbot:v5.10.0 > ./deployment/images/certbot.tar
	podman save docker.io/redis:8.6.10-alpine > ./deployment/images/redis.tar
	podman save docker.io/memcached:1.6.47 > ./deployment/images/memcached.tar
	podman save docker.io/pihole/pihole:2026.12.0 > ./deployment/images/pihole.tar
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
	podman load < ./deployment/images/redis.tar
	podman load < ./deployment/images/memcached.tar
	podman load < ./deployment/images/pihole.tar
ifeq ($(EA_ENABLED),true)
	podman load < ./deployment/images/easyappointments.tar
endif
ifeq ($(EMAIL_ENABLED),true)
	podman load < ./deployment/images/docker-mailserver.tar
endif
