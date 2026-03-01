#!/bin/bash
apt-get update
apt-get install -y apache2 stress
systemctl start apache2
systemctl enable apache2
echo "<html><body><h1>Auto-Scaled Web Server Running on GCP</h1></body></html>" > /var/www/html/index.html
