# Usage Guide

This toolkit provides three functions:

1. Export RTP PCAP files by caller phone number (`find_sdp_by_caller_phone_number.sh`)
2. Extract AMR audio from RTP PCAP (`amr_extractor`)
3. Transcode AMR to playable WAV (`amrnb-dec`)

Since steps 1 and 2 may generate multiple output files, run each step individually and verify the results before proceeding.  
If the amr_extractor or amrnb-dec fails to execute cause of glibc, update your Linux kernel to version 4.18.0 or higher.

---

## 1. Export RTP PCAP

**Command:**

```sh
./find_sdp_by_caller_phone_number.sh <sip_pcap_path> <phone_number> [media_pcap_path] [output_directory]
```

### Parameters

* **Parameter 1**: Path to the PCAP file containing SIP packets (**required**)
* **Parameter 2**: Caller phone number (**required**)
* **Parameter 3**: Path to the PCAP file containing RTP packets (**optional**)

  * If not specified, the SIP PCAP will be used.
* **Parameter 4**: Output directory for RTP PCAP files (**optional**)

  * If not specified, the current directory will be used.

### Example

```sh
./find_sdp_by_caller_phone_number.sh ./sip.pcap 1234567 ./rtp.pcap /tmp
```

### Output

All extracted RTP PCAP files are saved in the specified directory.

Filename format:

```
CallID-WiresharkFilter-rtp-dump.pcap
```

Example:

```sh
$ ls /tmp
0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.25.57&&udp.srcport==21380-rtp-dump.pcap
0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.25.87&&udp.srcport==28580-rtp-dump.pcap
0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.26.21&&udp.srcport==41780-rtp-dump.pcap
```

---

## 2. Extract AMR

**Command:**

```sh
./amr_extractor -mode=<AMR_MODE> <AMR_PCAP>
```

### Parameters

* **AMR_MODE**: RTP payload mode

  * `oa` → Octet-Aligned
  * `be` → Bandwidth-Efficient
* **AMR_PCAP**: RTP PCAP file path

### Example

```sh
./amr_extractor -mode=be /tmp/0TDR657WMIJfIvBprAyakzX9-ip.src==10.220.25.57&&udp.srcport==21380-rtp-dump.pcap
```

### Output

All extracted AMR audio files are saved in the current directory.

Filename format:

```
output-SSRC.amr
```

Example:

```sh
output-0x7CA9C6D2.amr
```

---

## 3. Transcode AMR to WAV

**Command:**

```sh
./amrnb-dec <input.amr> <output.wav>
```

### Parameters

* **Parameter 1**: Input AMR audio file
* **Parameter 2**: Output WAV file

### Example

```sh
./amrnb-dec output-SSRC.amr output.wav
```

### Output

Generates the specified WAV file, playable by most audio players.

##
1. support multiple sip pcap
2. filter from INVITE time and BYTE time