stop-nginx:
	- podman stop nginx
	- podman rm nginx

stop-db:
	- podman stop db
	- podman rm db

stop-wordpress:
	- podman stop wordpress
	- podman rm wordpress

stop-fail2ban:
	systemctl disable fail2ban
	systemctl stop fail2ban

stop-easyappointments:
	- podman stop easyappointments
	- podman rm easyappointments

stop-easyappointments-db:
	- podman stop easyappointments-db
	- podman rm easyappointments-db

stop-email:
	- podman stop email
	- podman rm email

stop-redis:
	- podman stop redis
	- podman rm redis

stop-memcached:
	- podman stop memcached
	- podman rm memcached

stop-pihole:
	- podman stop pihole
	- podman rm pihole
