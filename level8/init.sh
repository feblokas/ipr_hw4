#!/bin/bash
iptables -A INPUT -p tcp -s 10.0.0.2 --dport 80 -j ACCEPT
iptables -A INPUT -p tcp --dport 80 -j DROP

mkdir -p /var/www
echo "am nyam lives in $(hostname)!" > /var/www/index.html
systemd-run --unit=web python3 -m http.server 80 --directory /var/www
