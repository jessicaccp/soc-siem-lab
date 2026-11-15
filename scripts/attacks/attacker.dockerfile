# Attack tooling for T24 and T29. The tools run on the host network so the
# source address stays 192.168.122.1, the one Suricata sees on virbr0.
FROM alpine:3.22

RUN apk add --no-cache nmap nmap-scripts hydra openssh-client

WORKDIR /repo
