# Magisk-Module-with-network-tools

This repository contains the network tools and all other necessary files for the Magisk module with **NetworkTools**.

The executables are compiled for Android on **arm64** CPUs. All binaries are either statically linked or dynamically linked for the standard Android libraries only.
The binaries should work in **Android 13** and newer versions; they may also work in older Android versions.
 
The binaries from the Magisk Module are installed in the directory **/system/bin**.

To use one of the binaries from this repository without installing the Magisk module, download the binary from this repository and copy it to the phone into the directory **/data/local/tmp** or any other writable directory with execute permissions enabled. But note, that some tools neeeds a manual configuration if not installed via Magisk Module. See the description for the tool below for details.


Some tools in this Magisk Module need a terminfo database. The customize script in the module creates the terminfo directory **/data/local/tmp/usr/share/terminfo** if neither the directory **/system/etc/terminfo** nor the directory **/system/etc/terminfo** exists.

To manually create a terminfo database the tar file <a href="terminfo_files.tar">terminfo_files.tar</a> from the Magisk module can be used:

Copy the file <a href="terminfo_files.tar">terminfo_files.tar</a> to the phone, and execute as user **shell** in an  adb shell:
```
mkdir -p /data/local/tmp/usr/share && /data/local/tmp/usr/share && \
  tar -xf /data/local/tmp/terminfo_files.tar
```
(The tar file does not contain any hardlinks and can therefore be extracted by the user **shell**)

The customize script also creates the certificate bundle file **/system/etc/security/ca-certificates.crt**  required by some of the tools. The script adds all certificates found in the directory **/system/etc/security/cacerts** to the bundle file. To manually create a certificate bundle file with the certificates from that directory the script **<a href="/system/bin/create_certificate_bundle_file.sh">/system/bin/create_certificate_bundle_file.sh</a>** can be used. The usage for the script is:
```
flare:/data/local/tmp $ create_certificate_bundle_file.sh -h                                                                                                                                  
Usage: ./create_certificate_bundle_file.sh [certificate_bundle_file]
1|flare:/data/local/tmp/network_tools/system/bin $ 
```

This module's configuration script creates the files **/etc/hosts** and **/etc/resolv.conf** if they do not already exist. These files are preserved when the Magisk module is updated.

Please note that I have modified the source code for all tools that require the variables **TERM**, **TERMINFO**, **HOME**, and/or **SSL_CERT_FILE** so that default values are used for these variables if they are not defined.
(see the file <a href="system/usr/share/source/define_missing_environment_variables.c">system/usr/share/source/define_missing_environment_variables.c</a> in the Magisk module for the sourcecode for these modifications)


The changelog for the files in the repository is in the file <a href="./CHANGELOG">CHANGELOG</a>

The ZIP file with the Magisk Module is on the release page, the filename is **network_tools_<module_version>.zip**, for example: **network_tools_2.0.0.zip**

To create a ZIP file with the Magisk Module you can also download the repository to a PC with Linux and execute the script **create_zip.sh** in the directory with the files from this repository.

Or you fork this GitHub repository and use the GitHub Action "**Release**" to create a new release

----

General tools for trouble shooting issues in Android are available in this GitHub repository: [https://github.com/bnsmb/Magisk-Module-with-Debug-tools](https://github.com/bnsmb/Magisk-Module-with-Debug-tools)

Another GitHub repository with binaries for Android is [https://github.com/bnsmb/binaries-for-Android](https://github.com/bnsmb/binaries-for-Android/)

Scripts for maintaining Android are available in the [Magisk Module with my scripts](http://bnsmb.de/Magisk_Modules.html#Documentation_for_the_Magisk_Module_with_my_scripts).

----

# Binaries and scripts in this repository and in the Magisk Module

As of **16.12.2026** the repository contains these binaries and scripts:

----

## bmon 5.0		

Sourcecode: https://github.com/tgraf/bmon

**Note:** The source code has been adapted for use on Android.

**bmon** is a monitoring and debugging tool to capture networking related statistics and prepare them visually in a human friendly way

**bmon** needs root access

**bmon** needs a terminfo database.

**bmon** searches the terminfo database in this order:

- the value of the environment variable **TERMINFO**
- /data/local/tmp/usr/share/terminfo
- /data/local/tmp/sysroot/etc/terminfo
- /system/etc/terminfo
- /system_ext/etc/terminfo
- /product/etc/terminfo

**bmon** sets the environment variable **TERM** to **xterm-256color** if it is not defined.

**bmon** prints the name and the value of the environment variables with default values to STDERR if the environment variable **VERBOSE** contains a non-empty value .

----

## configure_wlan_monitor_mode.sh
	
**configure_wlan_monitor_mode.sh** is a shell script to enable or disable monitor mode for the WLAN interface

The usage for the script is:
```
ASUS_I006D:/ # configure_wlan_monitor_mode.sh -h

 Usage: configure_wlan_monitor_mode.sh [on|off|enable|disable|status] [if=interface] [executable_to_execute] [parameter_for_the executable]
 
 The default interface is wlan0
 
ASUS_I006D:/ #
```

Be aware that enabling the monitor mode disables WiFi.

To check the current WiFi status use
```
settings get global wifi_on
```

To enable WiFi again after disabling the monitor mode use the command
```
svc wifi enable
```
----

## curl 8.24.0

Sourcecode: https://curl.se/download.html

**Note:** The source code has been adapted for use on Android.

```
ASUS_I006D:/ # /system/bin/curl --version 
curl 8.24.0 (aarch64-unknown-linux-gnu) libcurl/8.24.0 OpenSSL/3.5.8 zlib/1.3.1.1-motley brotli/1.0.9 zstd/1.5.6 libidn2/2.3.7 libpsl/0.21.5 libssh2/1.11.0 nghttp2/1.63.0-DEV
Release-Date: 2026-12-09
Protocols: dict file ftp ftps gopher gophers http https imap imaps ipfs ipns mqtt mqtts pop3 pop3s rtsp scp sftp smtp smtps telnet tftp ws wss
Features: alt-svc AsynchDNS brotli CAcert HSTS HTTP2 HTTPS-proxy IDN IPv6 Largefile libz PSL SSL threadsafe UnixSockets zstd
[clang19 toolchain] [shell@localhost /data/local/tmp/develop/curl-8.24.0]$ 
```

**curl** searches the certificate bundle file in this order:

- the value of the environment variable **SSL_CERT_FILE** if set
- ./ca-certificates.crt
- $HOME/ca-certificates.crt
- /etc/security/ca-certificates.crt
- /data/local/tmp/sysroot/etc/security/ca-certificates.crt 

**curl** was build with embedded certificates.

To use another certificate bundle file, set the environment variable **SSL_CERT_FILE** before starting **curl**.

**curl** prints the name and the value of the environment variables with default values to STDERR if the environment variable **VERBOSE** contains a non-empty value .


----
## dhtest 1.5

Sourcecode: https://github.com/saravana815/dhtest

**dhtest** is a DNS client test program

**dhtest** needs root access

----

## dig, mdig, host, nsloookup, nsupdate from bind 9.11

Sourcecode: https://gitlab.isc.org/ 	
	
**dig** is the Linux tool for hostname resolution via DNS server

**mdig**, **host**, **nslookup**, and **nsupdate** can also be used for hostname resolution.

**Note:**

The binaries **dig**, **mdig**, **host**, **nslookup**, and **nsupdate** are from **bind version 9.11**.

The download link for the source is https://gitlab.isc.org/isc-projects/bind9/-/branches?state=all&sort=updated_desc&search=9.11

The binaries from **bind** use the file **/etc/resolv.conf** to get the nameserver to use. The file **resolv.conf** in the Magisk Module is:
```
ASUS_I006D:/ $ cat /system/etc/resolv.conf                                                                                               
nameserver 8.8.8.8
nameserver 1.1.1.1

ASUS_I006D:/ $
```
To use **dig** on phones without the file **resolv.conf** use the **dig** parameter for the nameserver to use - for example to ask the nameserver **192.168.1.1**:
```
ASUS_I006D:/ $ dig www.heise.de @192.168.1.1 +short
193.99.144.85
ASUS_I006D:/ $
```
To change the default nameserver, edit the file **/data/adb/modules/network_tools/system/etc/resolv.conf**. 

----

## fping 5.5

Sourcecode: https://github.com/schweikert/fping

"fping is a program to send ICMP echo probes to network hosts, similar to ping, but much better performing when pinging multiple hosts."

**fping** needs root access.


----


## hping2 2.0.0 release candidate

Sourcecode: https://gnu.msn.by/directory/All_Packages_in_Directory/Hping2.html

**hping2** sends custom ICMP/UDP/TCP packets and to display target replies.

----

## ifstat

Sourcecode: http://gael.roualland.free.fr/ifstat/ 	

"**ifstat** is a tool to report network interfaces bandwith just like vmstat/iostat do for other system counters. "

----

## iperf3 3.17.1

Sourcecode: https://github.com/esnet/iperf/

"**iperf3** is a tool for active measurements of the maximum achievable bandwidth on IP networks." 	

----

## iptraf-ng

Sourcecode: https://github.com/iptraf-ng/iptraf-ng

**Note:** The source code has been adapted for use on Android.

"**IPTraf-ng** is a console-based network monitoring program for Linux that displays information about IP traffic. "

**iptraf-ng** needs root access

**iptraf-ng** needs a terminfo database.

**iptraf-ng** searches the terminfo database in this order:

- the value of the environment variable **TERMINFO**
- /data/local/tmp/usr/share/terminfo
- /data/local/tmp/sysroot/etc/terminfo
- /system/etc/terminfo
- /system_ext/etc/terminfo
- /product/etc/terminfo

**iptraf-ng** sets the environment variable **TERM** to **xterm-256color** if it is not defined.

**iptraf-ng** needs some directories for data; these directories will be created by **iptraf-ng** if they do not yet exist.

The working directories can be defined with these environment variables

| Environment variable | default value |
|---|---|
| IPTRAF_NG_WORK_DIR | /data/local/tmp/iptraf-ng/work |
| IPTRAF_NG_LOG_DIR |  /data/local/tmp/iptraf-ng/log |
| IPTRAF_NG_LOCK_DIR | /data/local/tmp/iptraf-ng/lock | 

**iptraf-ng** prints the name and the value of the environment variables with default values to STDERR if the environment variable **VERBOSE** contains a non-empty value .

**iptraf-ng** creates the PID file **/dev/iptraf-ng.pid**


----

## links 2.30

Sourcecode: http://links.twibright.com 	

**Note:** The source code has been adapted for use on Android.

**links** is a text mode web browser 	

**links** searches the certificate bundle file in this order:

- the value of the environment variable **SSL_CERT_FILE** if set
- ./ca-certificates.crt
- $HOME/ca-certificates.crt
- /etc/security/ca-certificates.crt
- /data/local/tmp/sysroot/etc/security/ca-certificates.crt 

If the environment variable **HOME** is not set or is set to “/”, **lynx** uses the directory **/data/local/tmp/sysroot/home/\<username\>** as the home directory; if this directory does not exist, **/data/local/tmp** is used.

**links** prints the name and the value of the environment variables with default values to STDERR if the environment variable **VERBOSE** contains a non-empty value .

----
	
## logger from the GNU inetutils 2.5

Sourcecode: https://www.gnu.org/software/inetutils/inetutils.html

**logger**  writes messages to loghosts (= syslog server).

The name of the **logger** binary from the **GNU inetutils** provided by this Magisk Module is **glogger**.

The **logger** from the **GNU inetutils** can not be used to write a message to the logs on the Android OS. But it can be used to write a log message to an external loghost.

**Example**

To write a message to the loghost **192.168.1.126** use
```
glogger -p user.error -h 192.168.1.126 "Hallo Ihr da draussen"
```

----

## lynx 2.9.3

Sourcecode: https://lynx.invisible-island.net/ 	

**Note:** The source code has been adapted for use on Android.

**lynx** is a text mode web browser

**lynx** searches the certificate bundle file in this order:

- the value of the environment variable **SSL_CERT_FILE** if set
- ./ca-certificates.crt
- $HOME/ca-certificates.crt
- /etc/security/ca-certificates.crt
- /data/local/tmp/sysroot/etc/security/ca-certificates.crt 

**lynx** needs a terminfo database.

**lynx** searches the terminfo database in this order:

- the value of the environment variable **TERMINFO**
- /data/local/tmp/usr/share/terminfo
- /data/local/tmp/sysroot/etc/terminfo
- /system/etc/terminfo
- /system_ext/etc/terminfo
- /product/etc/terminfo

**lynx** sets the environment variable **TERM** to **xterm-256color** if it is not defined.

If the environment variable **HOME**  is not set or is set to “/”, **lynx** uses the directory **/data/local/tmp/sysroot/home/\<username\>** as the home directory; if this directory does not exist, **/data/local/tmp** is used.

**lynx** searches the file **lynx.cfg** in this order:

- ./lynx.cfg
- $HOME/lynx/lynx.cfg
- /data/local/tmp/sysroot/etc/lynx.cfg
- /system/etc/lynx.cfg

If no **lynx.cfg** file is found, lynx uses **/dev/null**.

Use either the environment variable **LYNX_CFG** or the parameter **-cfg=FILENAME** to select another cfg file.


**lynx** searches the file **lynx.lss** in this order:

- ./lynx.lss
- $HOME/lynx/lynx.lss
- /data/local/tmp/sysroot/etc/lynx.ss
- /system/etc/lynx.lss

If no **lynx.lss** file is found, **lynx** uses **/dev/null**.

Use either the environment variable **LYNX_LSS** or the parameter **-lss=FILENAME** to select another lss file.

**lynx** prints the name and the value of the environment variables with default values to STDERR if the environment variable **VERBOSE** contains a non-empty value .

----

## mtr 0.97

Sourcecode: https://www.bitwizard.nl/mtr or https://github.com/traviscross/mtr

**Note:** The source code has been adapted for use on Android.

"**mtr** combines the functionality of the 'traceroute' and 'ping' programs in a single network diagnostic tool."

**mtr** needs root access.

**mtr** searches the terminfo database in this order:

- the value of the environment variable **TERMINFO**
- /data/local/tmp/usr/share/terminfo
- /data/local/tmp/sysroot/etc/terminfo
- /system/etc/terminfo
- /system_ext/etc/terminfo
- /product/etc/terminfo

**mtr** sets the environment variable **TERM** to **xterm-256color** if it is not defined.

**mtr** prints the name and the value of the environment variables with default values to STDERR if the environment variable **VERBOSE** contains a non-empty value .

To execute **mtr** as user **shell** an additional SELinux permission is required. The **service.sh** script in the Magisk module adds this SELinux permission using the binary **magiskpolicy** :
```
magiskpolicy --live "allow shell port icmp_socket { name_bind }"
```
---

## ncat  7.9.3

Sourcecode: https://nmap.org/ncat

**ncat** is the swiss army knife for the network

----

## NcFTP 3.2.7 	

Sourcecode: https://www.ncftp.com/ 	

**NcFTP** is a ftp client

The configuration directory for **NcFTP** is **/data/local/tmp/ncftp_config**; to change the directory set and export the variable **NCFTPDIR** before calling **NcFTP** 

The executables

- ncftp  
- ncftpbatch  
- ncftpget  
- ncftpls  
- ncftpput  
- ncftpspooler

are part of **NcFTP**


----
	
## netperf, netserver 2.7.0

Sourcecode: https://hewlettpackard.github.io/netperf/ 	

**netperf** is a network benchmark tool

----

## net-tools 3.14-alpha

Sourcecode: https://github.com/ecki/net-tools

The binaries from the **net-tools** are in the directory

**/system/bin/net-tools** 

- arp
- dnsdomainname
- hostname
- ifconfig
- ipmaddr
- iptunnel
- netstat
- rarp
- route

**netstat** is compiled with SELinux support (the other tools do not support SElinux)

----

## network tools from LineageOS 22.x	

The binaries from **LineageOS 22.x** are in the directory

**/system/bin/los22**

- tcpdump (4.99.4)
- arping (iputils-s20121221)
- traceroute6 (iputils-s20121221)
- tracepath

----

## ngrep 1.49.0

Sourcecode: https://github.com/jpr5/ngrep 	

**ngrep** is a grep for network packets 	

----
## nmap 7.93

Sourcecode: https://nmap.org/

**Note:** The source code has been adapted for use on Android.

**nmap** is a port scanner.

```
ASUS_I006D:/data/local/tmp $  /system/bin/nmap --version
Nmap version 7.93 ( https://nmap.org )
Platform: aarch64-unknown-linux-android
Compiled with: nmap-liblua-5.3.6 openssl-3.5.8 nmap-libssh2-1.10.0 libz-1.3.1.1-motley nmap-libpcre-7.6 nmap-libpcap-1.10.1 nmap-libdnet-1.12 ipv6
Compiled without:
Available nsock engines: epoll poll select
ASUS_I006D:/data/local/tmp $ 
```

**nmap** uses a hardcoded service list if neither the file **nmap-services** in the directory with the **nmap** binary nor the file **/data/local/tmp/sysroot/etc/services** exists.
All definition files for **nmap** (filename **nmap-***) are in the directory **/system/bin** in the Magisk Module.

**nmap** uses the file **/etc/resolv.conf** to resolve hostnames via a DNS server; if that file does not exist, it uses the file **nmap-resolv**  in the directory where the **nmap** binary is located. If neither file exists, **nmap** uses a built-in **resolv.conf** file with the name servers **1.1.1.1** and **8.8.8.8**

**Example:**
```
flare:/data/local/tmp $ VERBOSE=1 ./nmap www.heise.de
Starting Nmap 7.93 ( https://nmap.org ) at 2026-12-21 12:02 CET
VERBOSE: nmap-services not found via nmap_fetchfile, falling back to /data/local/tmp/sysroot/etc/services
VERBOSE: /data/local/tmp/sysroot/etc/services does not exist or is not readable, using built-in fallback service table
VERBOSE: /etc/resolv.conf not readable, trying nmap-resolv via nmap_fetchfile
VERBOSE: no resolv.conf or nmap-resolv found, using built-in fallback nameservers
Nmap scan report for www.heise.de (193.99.144.85)
Host is up (0.014s latency).
Other addresses for www.heise.de (not scanned): 2a02:2e0:3fe:1001:7777:772e:2:85
Not shown: 989 filtered tcp ports (no-response), 4 filtered tcp ports (host-unreach)
PORT     STATE  SERVICE
22/tcp   closed ssh
80/tcp   open   http
443/tcp  open   https
444/tcp  closed snpp
554/tcp  open   rtsp
7070/tcp open   realserver
9100/tcp closed jetdirect

Nmap done: 1 IP address (1 host up) scanned in 4.33 seconds
flare:/data/local/tmp $ 
```
The binary **nping** is part of the nmap package; **nping** needs root access.

**nmap** write the name of the **resolv.conf** file and the name of the **services** file used to STDERR if the variable **VERBOSE** is set.


----

## rustscan 2.3.0

Sourcecode; https://github.com/RustScan/RustScan

**rustscan** is a port scanner

----
	
## socat 1.8.1.3

Sourcecode: https://openhub.net/p/socat
	
"**socat** is a relay for bidirectional data transfer between two independent data channels. Each of these data channels may be a file, pipe, device (terminal or modem, etc.), socket (Unix, IP4, IP6 - raw, UDP, TCP), SSL, a client for SOCKS4, or proxy CONNECT. It supports broadcasts and multicasts, abstract Unix sockets, Linux tun/tap, GNU readline, and PTYs."

The binaries **fping** and **filan** and the scripts **socat-broker.sh**, **socat-chain.sh**, and **socat-mux.sh** are part of the **socat** package.


----

## stunnel 5.82

Sourcecode: https://www.stunnel.org/

"**Stunnel** is a proxy designed to add TLS encryption functionality to existing clients and servers without changing their code."

----

## tcpdump 4.99.7

Sourcecode: https://www.tcpdump.org/

**tcpdump** is a command-line packet analyzer.

```
ASUS_I006D:/ $ /data/local/tmp/tcpdump --version
tcpdump version 4.99.7
libpcap version 1.11.1 (64-bit time_t, with TPACKET_V3)
OpenSSL 3.5.8 25 Aug 2026
64-bit build, 64-bit time_t
ASUS_I006D:/ $ 
```
 **tcpdump** needs root access.

---

## telnet from the GNU inetutils 2.5

Sourcecode: https://www.gnu.org/software/inetutils/inetutils.html

----

## tftp from the GNU inetutils 2.5

Sourcecode: https://www.gnu.org/software/inetutils/inetutils.html

---

## wget2 2.3.0

Sourcecode: https://gitlab.com/gnuwget/wget2

**Note:** The source code has been adapted for use on Android.


```
ASUS_I006D:/ # /system/bin/wget2 --version                    
GNU Wget2 2.3.0 - multithreaded metalink/file/website downloader

+digest +https +ssl/openssl +ipv6 +iri +large-file -nls -ntlm -opie +psl -hsts
+iconv +idn2 +zlib +lzma +brotlidec +zstd +bzip2 +lzip +http2 -gpgme

Copyright (C) 2012-2015 Tim Ruehsen
Copyright (C) 2015-2026 Free Software Foundation, Inc.

License GPLv3+: GNU GPL version 3 or later
<http://www.gnu.org/licenses/gpl.html>.
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

Please send bug reports and questions to <bug-wget@gnu.org>.
ASUS_I006D:/ # 
```

**wget2** searches the certificate bundle file in this order:

- the value of the environment variable **SSL_CERT_FILE** if set
- ./ca-certificates.crt
- $HOME/ca-certificates.crt
- /etc/security/ca-certificates.crt
- /data/local/tmp/sysroot/etc/security/ca-certificates.crt

To use another certificate bundle file, set the environment variable **SSL_CERT_FILE** before starting **wget2**.

**wget2** prints the name and the value of the environment variables with default values to STDERR if the environment variable **VERBOSE** contains a non-empty value .

----

## x3270 v4.3ga9

Sourcecode: https://x3270.miraheze.org/wiki/Downloads

The binaries are in the directory

**/system/bin/tn3270**

- b3270
- c3270
- pr3287
- prtodir
- s3270
- x3270if
- playback

**x3270** is a family of IBM 3270 terminal emulators and related tools.
   


----

