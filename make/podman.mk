podman-cleanup:
	podman system reset -f

podman-create-network:
	podman network create --subnet 10.0.1.0/24 --ipv6 --interface-name podman-main podman_network
	podman network create --subnet 10.0.2.0/24 --disable-dns --interface-name podman-phl pihole_network

podman-info:
	podman ps -w 1

podman-stats:
	podman stats -i 1

podman-resources:
	systemctl status podman-group.slice
