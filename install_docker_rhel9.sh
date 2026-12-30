#!/bin/bash


read -p "Press Enter to continue or Ctrl-c to exit."


echo -n "# Check for root access... "
if [ `whoami` != root ]; then
        echo -e "ERROR\nPlease run this script as root or using sudo"
        exit
else
        echo "Success"
fi


echo "install yum-config-manager utility"
# install yum-config-manager utility
yum install -y yum-utils
echo "Success"

echo "set up stable repository"
# set up stable repository
yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
echo "Success"

echo "install latest version of Docker engine and container"
# install latest version of Docker engine and container
yum install -y docker-ce docker-ce-cli containerd.io
echo "Success"


echo "start docker"
# start docker
systemctl start docker
echo "Success"

echo "download latest docker-compose"
curl -L "https://github.com/docker/compose/releases/download/v5.8.1/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose
echo "Success"

echo "test docker"
docker info

