clear
echo "#########################################################################################"
echo "#                                                                                       #"
echo "# This script will install and configure MongoDB on RHEL 8.                           #"
echo "#                                                                                       #"
echo "# If you are installing MongoDB on a different version of CentOS or Red Hat or on       #"
echo "# another Linux distribution, you need to modify the script before running it.          #"
echo "#                                                                                       #"
echo "# Examine the content of the script before running it and make sure it corresponds      #"
echo "# to the instructions from the HCL Sametime product documentation and to the            #"
echo "# instructions from the official MongoDB documentation.                                 #"
echo "#                                                                                       #"
echo "# Support Statement:                                                                    #"
echo "# HCL publishes the script as a sample without any warranties.                          #"
echo "#                                                                                       #"
echo "#########################################################################################"
echo ""

read -p "Press Enter to continue or Ctrl-c to exit."


echo -n "# Check for root access... "
if [ `whoami` != root ]; then
	echo -e "ERROR\nPlease run this script as root or using sudo"
	exit
else 
	echo "Success"
fi

# install packets
apt install gnupg curl -y

# import mongodb public key
curl -fsSL https://pgp.mongodb.com/server-8.0.asc | gpg -o /usr/share/keyrings/mongodb-server-8.0.gpg --dearmor

# create list file
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-8.0.list

# reload package database
apt update

echo -n "# Install MongoDB... "
apt install mongodb-org -y
echo "Success: " 

echo -n "# Start MongoDB... "
# systemctl start mongod
systemctl start mongod
echo "Success"


echo "# Enable MongoDB to start automatically at system boot... "
systemctl enable mongod
echo "Success"

# wait until mongodb ready
sleep 15

echo "# Configure MongoDB for Sametime Premium... "
echo $'use admin' >init.js
echo $'db.createUser({user: "sametimeUser", pwd: "sametime", roles:[{role:"readWrite", db:"chatlogging"},{ role:"readWrite", db:"mobileOffline"},{ role:"readWrite", db:"meeting"},{role:"dbAdmin", db:"meeting"},{role:"userAdminAnyDatabase", db:"admin"}]})' >>init.js
echo $'use chatlogging' >>init.js
echo $'db.EVENTS.insertOne({"_id" : "dummy"})' >>init.js
echo $'db.SESSIONS.insertOne({"_id" : "dummy"})' >>init.js

mongosh < init.js
rm -f init.js
echo "Success" 


echo -n "# Stop MongoDB... "
# systemctl stop mongod
systemctl stop mongod
echo "Success"

echo -n "# Enable all network interfaces and replication... "
sed -i 's/^  bindIp:.*/\ \ bindIpAll: true/g' /etc/mongod.conf
sed -i 's/^#replication:.*/replication:\n\ \ replSetName: rs0/g' /etc/mongod.conf
echo "Success" 

echo -n "# Start MongoDB... "
# systemctl start mongod
systemctl start mongod
echo "Success"

# wait until mongodb ready
sleep 15

echo -n "# Initiate replication set... "
mongosh --eval "rs.initiate()"
echo "Success"


echo "MongoDB Installation and Configuration for HCL Sametime Premium done"

