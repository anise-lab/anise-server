#!/bin/bash

FILE="/tmp/rebootme.blah"

if [ -f "$FILE" ]; then
	echo "File $FILE exists. Restarting system..."
	/sbin/shutdown -r now
else
	echo "File $FILE does not exists. No action taken."
fi

# don't forget to make this script executable via chmod +x rebootme.sh
