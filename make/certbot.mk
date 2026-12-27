certbot-issue:
	- $(MAKE) start-nginx-certbot
	- $(MAKE) certbot-issue-website
	- $(MAKE) certbot-issue-old-website
ifeq ($(EMAIL_ENABLED),true)
	- $(MAKE) certbot-issue-email
endif
ifeq ($(EA_ENABLED),true)
	- $(MAKE) certbot-issue-easyappointments
endif
	- $(MAKE) stop-nginx

certbot-issue-website:
	- podman rm certbot
	podman run \
		--rm \
		--name certbot \
		--network podman_network \
		-v ./deployment/data/letsencrypt/data:/etc/letsencrypt \
		-v ./deployment/data/letsencrypt/acme:/app/acme \
		docker.io/certbot/certbot:v5.10.0 certonly \
		--webroot \
		--webroot-path=/app/acme \
		-d ${BASE_URL} \
		-d www.${BASE_URL} \
		--email postmaster@${BASE_URL} \
		--agree-tos \
		--no-eff-email

certbot-issue-email:
	- podman rm certbot
	podman run \
		--rm \
		--name certbot \
		--network podman_network \
		-v ./deployment/data/letsencrypt/data:/etc/letsencrypt \
		-v ./deployment/data/letsencrypt/acme:/app/acme \
		docker.io/certbot/certbot:v5.10.0 certonly \
		--webroot \
		--webroot-path=/app/acme \
		-d mail.${BASE_URL} \
		--email postmaster@${BASE_URL} \
		--agree-tos \
		--no-eff-email

certbot-issue-old-website:
	@if [ -n "${OLD_BASE_URL}" ]; then \
		podman rm certbot; \
		podman run \
			--rm \
			--name certbot \
			--network podman_network \
			-v ./deployment/data/letsencrypt/data:/etc/letsencrypt \
			-v ./deployment/data/letsencrypt/acme:/app/acme \
			docker.io/certbot/certbot:v5.10.0 certonly \
			--webroot \
			--webroot-path=/app/acme \
			-d ${OLD_BASE_URL} \
			-d www.${OLD_BASE_URL} \
			--email postmaster@${BASE_URL} \
			--agree-tos \
			--no-eff-email; \
	fi

certbot-issue-easyappointments:
	- podman rm certbot
	podman run \
		--rm \
		--name certbot \
		--network podman_network \
		-v ./deployment/data/letsencrypt/data:/etc/letsencrypt \
		-v ./deployment/data/letsencrypt/acme:/app/acme \
		docker.io/certbot/certbot:v5.10.0 certonly \
		--webroot \
		--webroot-path=/app/acme \
		-d ${EA_URL}.${BASE_URL} \
		--email postmaster@${BASE_URL} \
		--agree-tos \
		--no-eff-email

certbot-renew:
	- $(MAKE) start-nginx-certbot
	- podman rm certbot
	podman run \
		--rm \
		--name certbot \
		--network podman_network \
		-v ./deployment/data/letsencrypt/data:/etc/letsencrypt \
		-v ./deployment/data/letsencrypt/acme:/app/acme \
		docker.io/certbot/certbot:v5.10.0 renew
	- $(MAKE) stop-nginx-certbot

certbot-delete-certificate:
	- podman rm certbot
	podman run \
		--rm \
		--name certbot \
		--network podman_network \
		-v ./deployment/data/letsencrypt/data:/etc/letsencrypt \
		-v ./deployment/data/letsencrypt/acme:/app/acme \
		docker.io/certbot/certbot:v5.10.0 delete \
		--cert-name ${URL}
