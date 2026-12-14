#!/bin/bash
dnf update -y
dnf install nginx -y
systemctl enable nginx
systemctl start nginx
echo "Hello from EC2 User Data!" > /usr/share/nginx/html/index.html
