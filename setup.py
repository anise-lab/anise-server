#!/usr/bin/env python3

import os

# add settings separated by lines
settings = ("# Fetch settings\n"
            "# list of clients (e.g. camera units)\n"
            "client_list = ['pi@192.168.0.101',\n"
               "'pi@192.168.0.102',\n"
               "'pi@192.168.0.103']\n"
            "client_password = 'whatever' # password for client\n"
            "client_data_path = '/home/pi/Data/' # path to data on client\n"
            "server_data_path = '/home/pi/Downloads/Data/' # path where data should go on server\n"
            "ext_paths = ['/mnt/chickenHDD1/Data/','/mnt/chickenHDD2/Data'] # list of external paths\n"
            "ext_checks = ['/mnt/chickenHDD1/Data/hello.check','/mnt/chickenHDD2/Data/hello.check'] # list of files to check if the external drive is mounted\n"
            )
# write settings to a file
with open('fetch_settings.py', 'w') as f:
    f.write(settings)

# make rebootme.sh executable
os.system("chmod +x rebootme.sh")

print('Successfully generated fetch settings')












