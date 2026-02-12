#!/usr/bin/env bash

set -euo pipefail

SIP_PCAP=${1:-}
PHONE_NUMBER=${2:-}
MEDIA_PCAP=${3:-$SIP_PCAP}
MEDIA_PCAP_OUTPUT="${4:-.}"


FILTER_FORMAT1="sip && sip.from.user == \"${PHONE_NUMBER}\""
FILTER_FORMAT2="sip && sip.r-uri == \"tel:${PHONE_NUMBER}\""

function Usage () {
	echo "Usage: $0 <sip pcap path> <phone number> [media pcap path] [rtp dump save directory]"
}

if ! command -v tshark >/dev/null 2>&1; then
	echo "install wireshark first"
	exit -1
fi

[[ $# -lt 2 ]] && Usage && exit 0
[[ ! -e "$SIP_PCAP" ]] && echo "sip pcap file not found" && Usage  &&  exit -1
[[ -z "$PHONE_NUMBER" ]] && echo "phone number is empty" && Usage  &&  exit -1

if [ ! -d ${MEDIA_PCAP_OUTPUT} ]; then 
	echo "rtp pcap output path not exist, create it now"
	mkdir -p ${MEDIA_PCAP_OUTPUT}
fi

CALL_IDS=$(tshark -r ${SIP_PCAP} -Y "$FILTER_FORMAT1" -T fields -e sip.Call-ID | sort -u)
if [ -z "$CALL_IDS" ] ; then
	echo "call id not found via sip.to.user, now try uri"
	CALL_IDS=$($(tshark -r ${SIP_PCAP} -Y "$FILTER_FORMAT2" -T fields -e sip.Call-ID | sort -u))
fi

if [ -z "$CALL_IDS" ] ; then
	echo "call id not found, quit now"
	exit 0
fi

function dump_rtp(){

	for RTP_FILTER in $@; do
		echo $RTP_FILTER
		tshark -r ${MEDIA_PCAP} -Y ${RTP_FILTER} -w ${MEDIA_PCAP_OUTPUT}/${CALL_ID}-${RTP_FILTER}-rtp-dump.pcap
	done
}

for CALL_ID in ${CALL_IDS}; do
	echo "CALL ID: ${CALL_ID}"
	RTP_FILTERS=$(tshark -r ${SIP_PCAP} -Y "sdp && sip.Call-ID == \"${CALL_ID}\""  \
		-T fields -e sdp.connection_info.address -e sdp.media.port -E separator=":" | sort -u | 
		awk -F',|:' '
			NF==2 { print "ip.src=="$1"&&udp.srcport=="$2 }
			NF==3 { print "(ip.src=="$1"||ip.src=="$2")&&udp.srcport=="$3 }
		')	
	dump_rtp $RTP_FILTERS
done

echo "finish dumpping rtp pcap to ${MEDIA_PCAP_OUTPUT}"


