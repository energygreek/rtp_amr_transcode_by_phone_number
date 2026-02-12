# Usage
This's a set of tools, in order to achieve 3 things:
1. export rtp pcap by caller's phone number via find_sdp_by_caller_phone_number.sh
2. extract amr from pcap  via amr_extractor
3. transcode amr format to playable wav

Because step 1 and step 2 could generate multiple files, so you must do these steps one by one.

## export rtp pcap

Usage: ./find_sdp_by_caller_phone_number.sh <sip pcap path> <phone number> [media pcap path] [rtp dump save directory]

* PARAMETER1 is path of pcap contains SIP, which is REQUIRED
* PARAMETER2 is the caller's phone number, which is REQUIRED
* PARAMETER3 is path of pcap contains rtp, which is OPTIONAL. SIP pcap will be used if not set
* PARAMETER4 is path of output path of rtp pcap, which is OPTIONAL. Current directory will be used if not set

Example:
```sh
./find_sdp_by_caller_phone_number.sh ./sip.pcap  1234567  ./rtp.pcap /tmp
```

OUTPUT: All rtp pcap files will be save to specified directory, of which name format is CallID-WiresharkFilter-rtp-dump.pcap.
```sh
$ ls /tmp
'0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.25.57&&udp.srcport==21380-rtp-dump.pcap'
'0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.25.87&&udp.srcport==28580-rtp-dump.pcap'
'0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.26.21&&udp.srcport==41780-rtp-dump.pcap'
```


## extract amr

Usage: ./amr_extractor -mode=${AMR_MODE}  ${AMR_PCAP}

* PARAMETER1 is RTP payload mode: oa (octet-aligned) or be (bandwidth-efficient)
* PARAMETER2 is RTP pcap path

Example
```sh
./amr_extractor -mode=be  /tmp/'0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.25.57&&udp.srcport==21380-rtp-dump.pcap'
```

OUTPUT: All amr audio files will be save to current diretory, of which name format is output-SSRC.amr
```sh
output-0x7CA9C6D2.amr
```
## transcode
Usage: ./amrnb-dec in.amr out.wav

* PARAMETER1 is input amr audio file
* PARAMETER2 is output wav file

Example
```sh
./amrnb-dec output-SSRC.amr output.wav
```

Output
It will generate the Specified wav file, that can playback by most audio player.

