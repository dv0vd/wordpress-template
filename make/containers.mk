start:
	- $(MAKE) start-db
	- $(MAKE) start-pihole
	- $(MAKE) start-memcached
	- $(MAKE) start-wordpress
	- $(MAKE) start-nginx
ifeq ($(BACKUP_ENABLED),true)
	- $(MAKE) easyappointments-backup-db
	- $(MAKE) easyappointments-backup-to-storage-vps
	- $(MAKE) email-backup-to-storage-vps
endif
ifeq ($(EMAIL_ENABLED),true)
	- $(MAKE) start-email
endif
ifeq ($(EA_ENABLED),true)
	- $(MAKE) start-easyappointments-db
	- $(MAKE) start-easyappointments
endif

start-local:
	- $(MAKE) start-db
	- $(MAKE) start-wordpress
	- $(MAKE) start-nginx-local
ifeq ($(EA_ENABLED),true)
	- $(MAKE) start-easyappointments-db
	- $(MAKE) start-easyappointments
endif

stop:
	- $(MAKE) stop-nginx
	- $(MAKE) stop-wordpress
	- $(MAKE) stop-memcached
	- $(MAKE) stop-pihole
	- $(MAKE) stop-db
ifeq ($(EA_ENABLED),true)
	- $(MAKE) stop-easyappointments
	- $(MAKE) stop-easyappointments-db
endif
ifeq ($(EMAIL_ENABLED),true)
	- $(MAKE) stop-email
endif