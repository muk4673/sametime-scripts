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

echo -n "# Add MongoDB repository... \n\n\n"
echo "[mongodb-org-8.0]" >/etc/yum.repos.d/mongodb-org-8.0.repo
echo "name=MongoDB Repository" >>/etc/yum.repos.d/mongodb-org-8.0.repo 
echo "baseurl=https://repo.mongodb.org/yum/redhat/8/mongodb-org/8.0/x86_64/" >>/etc/yum.repos.d/mongodb-org-8.0.repo 
echo "gpgcheck=1" >>/etc/yum.repos.d/mongodb-org-8.0.repo
echo "enabled=1" >>/etc/yum.repos.d/mongodb-org-8.0.repo 
echo "gpgkey=https://pgp.mongodb.org/server-8.0.asc" >>/etc/yum.repos.d/mongodb-org-8.0.repo
echo "Success" 

echo -n "# Install MongoDB... "
dnf install mongodb-org -y
echo "Success: " 

echo -n "# Open MongoDB port 27017 in firewall... "
firewall-cmd --zone=public --permanent --service=mongodb --add-port=27017/tcp >/nul
firewall-cmd --reload
echo "Success" 

# echo -n "# Restarting firewalld... "
# systemctl restart firewalld.service
# echo "Success" 

echo -n "# Start MongoDB... "
# systemctl start mongod
service mongod start
echo "Success"


echo "# Enable MongoDB to start automatically at system boot... "
systemctl enable mongod
echo "Success"


echo "# Configure MongoDB for Sametime Premium... "
echo $'use admin' >init.js
echo $'db.createUser({user: "sametimeUser", pwd: "sametime", roles:[{role:"readWrite", db:"chatlogging"},{ role:"readWrite", db:"mobileOffline"},{ role:"readWrite", db:"meeting"},{role:"dbAdmin", db:"meeting"},{role:"userAdminAnyDatabase", db:"admin"}]})' >>init.js
echo $'use chatlogging' >>init.js
echo $'db.EVENTS.insertOne({"_id" : "dummy"})' >>init.js
echo $'db.SESSIONS.insertOne({"_id" : "dummy"})' >>init.js

mongo < init.js
rm -f init.js
echo "Success" 


echo -n "# Stop MongoDB... "
# systemctl stop mongod
service mongod stop
echo "Success"

echo -n "# Enable all network interfaces and replication... "
sed -i 's/^  bindIp:.*/\ \ bindIpAll: true/g' /etc/mongod.conf
sed -i 's/^#replication:.*/replication:\n\ \ replSetName: rs0/g' /etc/mongod.conf
echo "Success" 

echo -n "# Start MongoDB... "
# systemctl start mongod
service mongod start
echo "Success"


echo -n "# Initiate replication set... "
mongo --eval 'rs.initiate()'
echo "Success"


echo "MongoDB Installation and Configuration for HCL Sametime Premium done"

