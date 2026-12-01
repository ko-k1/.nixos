# CLI security and networking utilities that work unrooted inside proot.
#
# Deliberately excluded: tcpdump/wireshark (need CAP_NET_RAW/root), nmap
# SYN/UDP scans (raw sockets), masscan, and ICMP-based traceroute/mtr.
# nmap is still useful for TCP connect scans (`nmap -sT`).
{ pkgs, ... }:
{
  environment.packages = with pkgs; [
    # Network diagnostics and DNS
    bind.dnsutils
    whois
    nmap
    netcat-openbsd
    socat

    # HTTP and TLS inspection: curl/jq are in environment.nix; wget
    # handles recursive downloads, xh is the human-friendly client, and
    # openssl inspects TLS.
    wget
    xh
    openssl

    # Basic web reconnaissance
    gobuster
  ];
}
