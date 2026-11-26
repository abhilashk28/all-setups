sudo yum update -y
sudo yum install wget -y
sudo yum install java-17-amazon-corretto-devel -y
sudo mkdir -p /app && cd /app
sudo wget -O nexus.tar.gz https://download.sonatype.com/nexus/3/latest-unix.tar.gz
sudo tar -xvf nexus.tar.gz
ls /app                                   # check the exact folder name
sudo mv /app/nexus-3* /app/nexus          # only works if exactly one match
sudo adduser nexus
sudo chown -R nexus:nexus /app/nexus /app/sonatype-work
echo 'run_as_user="nexus"' | sudo tee /app/nexus/bin/nexus.rc

sudo tee /etc/systemd/system/nexus.service > /dev/null << 'EOL'
[Unit]
Description=nexus service
After=network.target

[Service]
Type=forking
LimitNOFILE=65536
User=nexus
Group=nexus
ExecStart=/app/nexus/bin/nexus start
ExecStop=/app/nexus/bin/nexus stop
Restart=on-abort
TimeoutSec=600

[Install]
WantedBy=multi-user.target
EOL

sudo systemctl daemon-reload
sudo systemctl enable --now nexus
sudo systemctl status nexus
