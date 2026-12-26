#!/bin/sh
set -e

ip tuntap add tap0 mode tap
ip addr add 10.0.0.1/24 dev tap0
ip link set tap0 up

sysctl -w net.ipv4.ip_forward=1

# let the unikernel out, and only let in replies and the published port
iptables -t nat -A POSTROUTING -s 10.0.0.0/24 -o eth0 -j MASQUERADE
iptables -I FORWARD -i tap0 -j ACCEPT
iptables -I FORWARD -o tap0 -m conntrack \
  --ctstate ESTABLISHED,RELATED,DNAT -j ACCEPT

# port forwarding: host's 8090 o--o unikernel's 80
iptables -t nat -A PREROUTING -i eth0 -p tcp --dport 8090 -j DNAT --to-destination 10.0.0.2:80
